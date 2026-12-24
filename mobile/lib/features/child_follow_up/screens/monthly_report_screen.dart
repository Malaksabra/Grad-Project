import 'package:flutter/material.dart';

import '../../../shared/widgets/parent_card.dart';
import '../../../shared/widgets/section_art.dart';
import '../follow_up_texts.dart';
import '../widgets/follow_up_page.dart';
import '../widgets/monthly_report_view.dart';

/// The basic monthly report (requirement 11.2). The AI report (11.3) will be
/// added here later.
class MonthlyReportScreen extends StatelessWidget {
  const MonthlyReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FollowUpPage(
      title: FollowUpTexts.reportTitle,
      subtitle: FollowUpTexts.reportNote,
      art: SectionArtKind.report,
      children: [ParentCard(child: MonthlyReportView())],
    );
  }
}
