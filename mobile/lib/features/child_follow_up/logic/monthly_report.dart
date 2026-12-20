import '../../../core/stars/stars_manager.dart';

/// The parts of the basic monthly report. "What I want to say" and pain
/// messages give no stars and are not scored, so they are not in it.
enum ReportSection {
  signs('الإشارات', 'صح من أول مرة'),
  routines('الروتين والاعتماد على النفس', null),
  stories('القصص', 'صح من أول مرة'),
  games('الألعاب', 'كسب');

  const ReportSection(this.label, this.rateLabel);

  final String label;

  /// What the success rate of the section measures, or null if it has none.
  final String? rateLabel;
}

/// How a section went compared with the month before.
enum SectionTrend { improved, same, declined, noComparison }

/// One answer or one game level, reduced to what the report needs.
typedef ReportAttempt = ({String day, bool success});

/// Everything recorded in the app, for any month (requirement 11.1).
class ReportData {
  const ReportData({
    this.stars = const [],
    this.signAnswers = const [],
    this.storyAnswers = const [],
    this.gameResults = const [],
  });

  final List<StarRecord> stars;

  /// Success: correct on the first try.
  final List<ReportAttempt> signAnswers;

  /// Success: correct on the first try.
  final List<ReportAttempt> storyAnswers;

  /// Success: the level was won.
  final List<ReportAttempt> gameResults;
}

/// One section of one month's report.
class SectionSummary {
  const SectionSummary({
    required this.section,
    required this.units,
    required this.rate,
    required this.trend,
  });

  final ReportSection section;

  /// Units completed this month (one star each, at most one a day per unit).
  final int units;

  /// Share of successes from 0 to 1, or null if nothing was tried this month
  /// or the section has no rate.
  final double? rate;

  final SectionTrend trend;

  bool get hasActivity => units > 0 || rate != null;
}

/// The basic report of one month: the stars and how each section went
/// compared with the month before (requirement 11.2). Works offline.
class MonthlyReport {
  const MonthlyReport({
    required this.month,
    required this.stars,
    required this.previousStars,
    required this.sections,
  });

  /// Built from everything recorded, for [month] (any day of it).
  factory MonthlyReport.build(ReportData data, DateTime month) {
    final current = _MonthFigures(data, monthKey(month));
    final previousMonth = DateTime(month.year, month.month - 1);
    final previous = _MonthFigures(data, monthKey(previousMonth));
    final canCompare = previous.hasAnything;

    return MonthlyReport(
      month: DateTime(month.year, month.month),
      stars: current.stars,
      previousStars: canCompare ? previous.stars : null,
      sections: [
        for (final section in ReportSection.values)
          SectionSummary(
            section: section,
            units: current.unitsOf(section),
            rate: current.rateOf(section),
            trend: canCompare
                ? _trend(current, previous, section)
                : SectionTrend.noComparison,
          ),
      ],
    );
  }

  /// The first day of the month.
  final DateTime month;
  final int stars;

  /// The stars of the month before, or null if nothing was recorded then,
  /// so there is nothing to compare with.
  final int? previousStars;

  final List<SectionSummary> sections;

  bool get canCompare => previousStars != null;

  bool get hasActivity => stars > 0 || sections.any((s) => s.hasActivity);

  List<ReportSection> get improvedSections => [
    for (final summary in sections)
      if (summary.trend == SectionTrend.improved) summary.section,
  ];

  /// A change in the success rate smaller than this is treated as the same,
  /// so one answer more or less does not flip the result.
  static const double rateThreshold = 0.05;

  /// The months that can be shown, oldest first: from the first month with
  /// any record to [now]'s month. Only [now]'s month if nothing is recorded.
  static List<DateTime> availableMonths(ReportData data, DateTime now) {
    final days = [
      for (final star in data.stars) star.day,
      for (final attempt in data.signAnswers) attempt.day,
      for (final attempt in data.storyAnswers) attempt.day,
      for (final attempt in data.gameResults) attempt.day,
    ];
    final last = DateTime(now.year, now.month);
    var first = last;
    for (final day in days) {
      final parsed = DateTime.tryParse(day);
      if (parsed == null) continue;
      final month = DateTime(parsed.year, parsed.month);
      if (month.isBefore(first)) first = month;
    }
    return [
      for (var month = first;
          !month.isAfter(last);
          month = DateTime(month.year, month.month + 1))
        month,
    ];
  }

  // Improved: the units or the success rate went up and neither went down.
  // Declined: the opposite. Anything else, or no change, is "the same".
  static SectionTrend _trend(
    _MonthFigures current,
    _MonthFigures previous,
    ReportSection section,
  ) {
    final unitsChange = current
        .unitsOf(section)
        .compareTo(previous.unitsOf(section));

    var rateChange = 0;
    final rate = current.rateOf(section);
    final previousRate = previous.rateOf(section);
    if (rate != null && previousRate != null) {
      final difference = rate - previousRate;
      if (difference >= rateThreshold) rateChange = 1;
      if (difference <= -rateThreshold) rateChange = -1;
    }

    final up = unitsChange > 0 || rateChange > 0;
    final down = unitsChange < 0 || rateChange < 0;
    if (up && !down) return SectionTrend.improved;
    if (down && !up) return SectionTrend.declined;
    return SectionTrend.same;
  }
}

/// The month of [moment] as text, like "2026-12".
String monthKey(DateTime moment) =>
    '${moment.year}-${moment.month.toString().padLeft(2, '0')}';

/// The counts of one month.
class _MonthFigures {
  _MonthFigures(ReportData data, String month)
    : _stars = [
        for (final star in data.stars)
          if (star.day.startsWith(month)) star.type,
      ],
      _signs = _inMonth(data.signAnswers, month),
      _stories = _inMonth(data.storyAnswers, month),
      _games = _inMonth(data.gameResults, month);

  final List<StarUnitType> _stars;
  final List<bool> _signs;
  final List<bool> _stories;
  final List<bool> _games;

  int get stars => _stars.length;

  bool get hasAnything =>
      _stars.isNotEmpty ||
      _signs.isNotEmpty ||
      _stories.isNotEmpty ||
      _games.isNotEmpty;

  int unitsOf(ReportSection section) {
    final types = switch (section) {
      ReportSection.signs => {StarUnitType.signSituation},
      ReportSection.routines => {
        StarUnitType.routine,
        StarUnitType.selfReliance,
      },
      ReportSection.stories => {StarUnitType.story},
      ReportSection.games => {StarUnitType.game},
    };
    return _stars.where(types.contains).length;
  }

  double? rateOf(ReportSection section) {
    final attempts = switch (section) {
      ReportSection.signs => _signs,
      ReportSection.stories => _stories,
      ReportSection.games => _games,
      ReportSection.routines => const <bool>[],
    };
    if (attempts.isEmpty) return null;
    return attempts.where((success) => success).length / attempts.length;
  }

  static List<bool> _inMonth(List<ReportAttempt> attempts, String month) => [
    for (final attempt in attempts)
      if (attempt.day.startsWith(month)) attempt.success,
  ];
}
