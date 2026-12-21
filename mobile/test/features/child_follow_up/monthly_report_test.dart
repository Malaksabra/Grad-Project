import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/core/stars/stars_manager.dart';
import 'package:grad_project/features/child_follow_up/logic/monthly_report.dart';

StarRecord _star(String day, StarUnitType type) =>
    StarRecord(day: day, type: type);

List<StarRecord> _stars(String day, StarUnitType type, int count) => [
  for (var i = 0; i < count; i++) _star(day, type),
];

List<ReportAttempt> _answers(String day, {required int right, int wrong = 0}) =>
    [
      for (var i = 0; i < right; i++) (day: day, success: true),
      for (var i = 0; i < wrong; i++) (day: day, success: false),
    ];

SectionSummary _section(MonthlyReport report, ReportSection section) =>
    report.sections.firstWhere((summary) => summary.section == section);

void main() {
  final december = DateTime(2026, 12, 21);

  test('counts only the stars of the month, per section', () {
    final report = MonthlyReport.build(
      ReportData(
        stars: [
          ..._stars('2026-12-02', StarUnitType.routine, 2),
          _star('2026-12-05', StarUnitType.selfReliance),
          _star('2026-12-06', StarUnitType.game),
          _star('2026-11-30', StarUnitType.story),
          _star('2027-01-01', StarUnitType.story),
        ],
      ),
      december,
    );

    expect(report.stars, 4);
    expect(_section(report, ReportSection.routines).units, 3);
    expect(_section(report, ReportSection.games).units, 1);
    expect(_section(report, ReportSection.stories).units, 0);
  });

  test('the first month with records has nothing to compare with', () {
    final report = MonthlyReport.build(
      ReportData(stars: _stars('2026-12-02', StarUnitType.story, 3)),
      december,
    );

    expect(report.canCompare, isFalse);
    expect(report.previousStars, isNull);
    expect(
      report.sections.map((s) => s.trend),
      everyElement(SectionTrend.noComparison),
    );
  });

  test('more units and a better first-try rate is an improvement', () {
    final report = MonthlyReport.build(
      ReportData(
        stars: [
          ..._stars('2026-11-10', StarUnitType.signSituation, 2),
          ..._stars('2026-12-10', StarUnitType.signSituation, 4),
        ],
        signAnswers: [
          ..._answers('2026-11-10', right: 1, wrong: 1),
          ..._answers('2026-12-10', right: 3, wrong: 1),
        ],
      ),
      december,
    );

    final signs = _section(report, ReportSection.signs);
    expect(signs.units, 4);
    expect(signs.rate, 0.75);
    expect(signs.trend, SectionTrend.improved);
    expect(report.previousStars, 2);
    expect(report.improvedSections, [ReportSection.signs]);
  });

  test('the same units but a better first-try rate is an improvement', () {
    final report = MonthlyReport.build(
      ReportData(
        stars: [
          _star('2026-11-10', StarUnitType.story),
          _star('2026-12-10', StarUnitType.story),
        ],
        storyAnswers: [
          ..._answers('2026-11-10', right: 1, wrong: 3),
          ..._answers('2026-12-10', right: 4),
        ],
      ),
      december,
    );

    expect(_section(report, ReportSection.stories).trend, SectionTrend.improved);
  });

  test('more units but a worse rate counts as the same', () {
    final report = MonthlyReport.build(
      ReportData(
        stars: [
          _star('2026-11-10', StarUnitType.signSituation),
          ..._stars('2026-12-10', StarUnitType.signSituation, 3),
        ],
        signAnswers: [
          ..._answers('2026-11-10', right: 4),
          ..._answers('2026-12-10', right: 1, wrong: 1),
        ],
      ),
      december,
    );

    expect(_section(report, ReportSection.signs).trend, SectionTrend.same);
  });

  test('a small change in the rate is treated as the same', () {
    final report = MonthlyReport.build(
      ReportData(
        stars: [
          _star('2026-11-10', StarUnitType.story),
          _star('2026-12-10', StarUnitType.story),
        ],
        storyAnswers: [
          ..._answers('2026-11-10', right: 20, wrong: 5),
          ..._answers('2026-12-10', right: 21, wrong: 5),
        ],
      ),
      december,
    );

    expect(_section(report, ReportSection.stories).trend, SectionTrend.same);
  });

  test('fewer units and no rate to make up for it is a decline', () {
    final report = MonthlyReport.build(
      ReportData(
        stars: [
          ..._stars('2026-11-10', StarUnitType.routine, 5),
          _star('2026-12-10', StarUnitType.routine),
        ],
      ),
      december,
    );

    expect(_section(report, ReportSection.routines).trend, SectionTrend.declined);
    expect(_section(report, ReportSection.routines).rate, isNull);
  });

  test('games use the share of levels won', () {
    final report = MonthlyReport.build(
      ReportData(gameResults: _answers('2026-12-10', right: 1, wrong: 3)),
      december,
    );

    expect(_section(report, ReportSection.games).rate, 0.25);
  });

  test('available months run from the first record to now', () {
    final months = MonthlyReport.availableMonths(
      ReportData(
        stars: [_star('2026-10-15', StarUnitType.game)],
        signAnswers: _answers('2026-11-01', right: 1),
      ),
      december,
    );

    expect(months, [
      DateTime(2026, 10),
      DateTime(2026, 11),
      DateTime(2026, 12),
    ]);
  });

  test('with no records only the current month is available', () {
    expect(MonthlyReport.availableMonths(const ReportData(), december), [
      DateTime(2026, 12),
    ]);
  });

  test('January compares with December of the year before', () {
    final report = MonthlyReport.build(
      ReportData(
        stars: [
          _star('2026-12-10', StarUnitType.game),
          ..._stars('2027-01-10', StarUnitType.game, 2),
        ],
      ),
      DateTime(2027, 1, 5),
    );

    expect(report.previousStars, 1);
    expect(_section(report, ReportSection.games).trend, SectionTrend.improved);
  });
}
