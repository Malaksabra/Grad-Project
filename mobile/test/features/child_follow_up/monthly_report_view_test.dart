import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/core/stars/stars_manager.dart';
import 'package:grad_project/features/child_follow_up/data/report_data_source.dart';
import 'package:grad_project/features/child_follow_up/follow_up_texts.dart';
import 'package:grad_project/features/child_follow_up/logic/monthly_report.dart';
import 'package:grad_project/features/child_follow_up/widgets/monthly_report_view.dart';

class _FakeSource implements ReportDataSource {
  _FakeSource(this.data);

  final ReportData data;

  @override
  Future<ReportData> read() async => data;
}

Widget _app(ReportData data) => MaterialApp(
  home: Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      body: SingleChildScrollView(
        child: MonthlyReportView(
          source: _FakeSource(data),
          now: () => DateTime(2026, 12, 21),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('shows this month, and the month before on the back arrow', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const ReportData(
          stars: [
            StarRecord(day: '2026-11-03', type: StarUnitType.story),
            StarRecord(day: '2026-12-03', type: StarUnitType.story),
            StarRecord(day: '2026-12-04', type: StarUnitType.story),
          ],
          storyAnswers: [
            (day: '2026-12-03', success: true),
            (day: '2026-12-03', success: false),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ديسمبر 2026'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text(FollowUpTexts.previousStarsLine(1)), findsOneWidget);
    expect(find.text(FollowUpTexts.improvedLine(['القصص'])), findsOneWidget);
    expect(find.text('صح من أول مرة: 50%'), findsOneWidget);

    await tester.tap(find.byTooltip(FollowUpTexts.previousMonth));
    await tester.pumpAndSettle();

    expect(find.text('نوفمبر 2026'), findsOneWidget);
    expect(find.text(FollowUpTexts.firstMonth), findsOneWidget);
  });

  testWidgets('a month with no records says so', (tester) async {
    await tester.pumpWidget(_app(const ReportData()));
    await tester.pumpAndSettle();

    expect(find.text(FollowUpTexts.noActivityThisMonth), findsOneWidget);
  });
}
