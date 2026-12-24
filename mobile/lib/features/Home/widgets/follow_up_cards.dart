import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/parent_card.dart';
import '../../../shared/widgets/section_art.dart';
import '../../child_follow_up/follow_up_texts.dart';
import '../../child_follow_up/questionnaire_texts.dart';
import '../../child_follow_up/screens/child_at_home_screen.dart';
import '../../child_follow_up/screens/monthly_report_screen.dart';
import '../../child_follow_up/screens/sessions_screen.dart';

/// Following the child: the sessions, the home questions and the monthly
/// report, one under the other like the sections above them. Each card opens
/// its own page.
class FollowUpCards extends StatelessWidget {
  const FollowUpCards({super.key, required this.lastSessionNote});

  final String lastSessionNote;

  static const double _gap = 14;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _FollowUpCard(
          title: FollowUpTexts.sessionsTitle,
          note: lastSessionNote,
          art: SectionArtKind.sessions,
          page: (_) => const SessionsScreen(),
        ),
        const SizedBox(height: _gap),
        _FollowUpCard(
          title: QuestionnaireTexts.sectionTitle,
          note: QuestionnaireTexts.cardNote,
          art: SectionArtKind.childAtHome,
          page: (_) => const ChildAtHomeScreen(),
        ),
        const SizedBox(height: _gap),
        _FollowUpCard(
          title: FollowUpTexts.reportTitle,
          note: FollowUpTexts.reportNote,
          art: SectionArtKind.report,
          page: (_) => const MonthlyReportScreen(),
        ),
      ],
    );
  }
}

class _FollowUpCard extends StatelessWidget {
  const _FollowUpCard({
    required this.title,
    required this.note,
    required this.art,
    required this.page,
  });

  final String title;
  final String note;
  final SectionArtKind art;
  final WidgetBuilder page;

  // The same sizes as the section cards above.
  static const double _artBox = 84;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ParentCard(
      onTap: () =>
          Navigator.of(context).push(MaterialPageRoute<void>(builder: page)),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          SoftIconBox(
            size: _artBox,
            child: SectionArt(art, size: _artBox - 14),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleLarge?.copyWith(
                    fontSize: 19,
                    height: 1.3,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  note,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_left_rounded, color: AppColors.primary),
        ],
      ),
    );
  }
}
