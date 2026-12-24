import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/parent_card.dart';
import '../../../shared/widgets/section_art.dart';
import '../logic/home_questionnaires.dart';
import '../logic/questionnaire_schedule.dart';
import '../models/home_questionnaire.dart';
import '../models/session_evaluation.dart';
import '../questionnaire_texts.dart';
import '../widgets/follow_up_page.dart';
import 'home_questionnaire_screen.dart';
import 'questionnaire_answers_screen.dart';

/// "طفلي في البيت": the parents' questions when they are open, and the
/// answers of the months before.
class ChildAtHomeScreen extends StatefulWidget {
  const ChildAtHomeScreen({super.key, this.today});

  /// Leave empty for the real day. Tests pass a fixed one.
  final DateTime? today;

  @override
  State<ChildAtHomeScreen> createState() => _ChildAtHomeScreenState();
}

class _ChildAtHomeScreenState extends State<ChildAtHomeScreen> {
  final HomeQuestionnaires _saved = HomeQuestionnaires.instance;

  @override
  void initState() {
    super.initState();
    _saved.load();
  }

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _saved,
      builder: (context, _) {
        final today = widget.today ?? dateOnly(DateTime.now());
        final month = _saved.monthToAnswer(today);
        final questionnaires = _saved.questionnaires;

        return FollowUpPage(
          title: QuestionnaireTexts.sectionTitle,
          subtitle: _statusLine(today, month),
          art: SectionArtKind.childAtHome,
          children: [
            if (month != null)
              FollowUpButton(
                label: QuestionnaireTexts.start,
                icon: Icons.checklist_rounded,
                onPressed: () => _open(HomeQuestionnaireScreen(month: month)),
              ),
            if (questionnaires.isNotEmpty) ...[
              const FollowUpHeading(QuestionnaireTexts.previous),
              for (final questionnaire in questionnaires)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _QuestionnaireCard(
                    questionnaire: questionnaire,
                    isStartingPoint: questionnaire == questionnaires.last,
                    onTap: () =>
                        _open(QuestionnaireAnswersScreen(id: questionnaire.id)),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }

  /// What to expect: the first time, a month that is open, or the next date.
  String _statusLine(DateTime today, DateTime? month) {
    final lastAnswer = _saved.questionnaires.firstOrNull?.answeredOn;
    if (lastAnswer == null) return QuestionnaireTexts.firstTime.current;
    final dates = MaterialLocalizations.of(context);
    if (month != null) {
      return QuestionnaireTexts.monthIsOpen(dates.formatMonthYear(month));
    }
    return QuestionnaireTexts.nextTime(
      dates.formatFullDate(
        QuestionnaireSchedule.nextOpening(today, lastAnswer),
      ),
    );
  }
}

/// The answers of one month.
class _QuestionnaireCard extends StatelessWidget {
  const _QuestionnaireCard({
    required this.questionnaire,
    required this.isStartingPoint,
    required this.onTap,
  });

  final HomeQuestionnaire questionnaire;
  final bool isStartingPoint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final month = MaterialLocalizations.of(
      context,
    ).formatMonthYear(questionnaire.month);

    return ParentCard(
      onTap: onTap,
      child: Row(
        children: [
          const SoftIconBox(
            size: 44,
            child: Icon(
              Icons.event_available_rounded,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isStartingPoint
                  ? '$month · ${QuestionnaireTexts.startingPoint}'
                  : month,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ),
          const Icon(Icons.chevron_left_rounded, color: AppColors.primary),
        ],
      ),
    );
  }
}
