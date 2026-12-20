import 'package:flutter/material.dart';

import '../../Home/home_style.dart';
import '../follow_up_style.dart';
import '../logic/home_questionnaires.dart';
import '../logic/questionnaire_schedule.dart';
import '../models/home_questionnaire.dart';
import '../models/session_evaluation.dart';
import '../questionnaire_texts.dart';
import '../screens/home_questionnaire_screen.dart';
import '../screens/questionnaire_answers_screen.dart';
import 'follow_up_panel.dart';

/// The "طفلي في البيت" part of the follow-up page: the parents' questions
/// when they are open, and the answers of the months before.
class QuestionnairePanel extends StatefulWidget {
  const QuestionnairePanel({super.key, this.today});

  /// Leave empty for the real day. Tests pass a fixed one.
  final DateTime? today;

  @override
  State<QuestionnairePanel> createState() => _QuestionnairePanelState();
}

class _QuestionnairePanelState extends State<QuestionnairePanel> {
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
    return FollowUpPanel(
      icon: Icons.home_outlined,
      title: QuestionnaireTexts.sectionTitle,
      child: ListenableBuilder(
        listenable: _saved,
        builder: (context, _) {
          final today = widget.today ?? dateOnly(DateTime.now());
          final month = _saved.monthToAnswer(today);
          final questionnaires = _saved.questionnaires;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _StatusLine(
                lastAnswer: questionnaires.firstOrNull?.answeredOn,
                month: month,
                today: today,
              ),
              if (month != null) ...[
                const SizedBox(height: FollowUpStyle.spacing),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: FollowUpStyle.card.accent,
                    minimumSize: const Size.fromHeight(
                      FollowUpStyle.minButtonHeight,
                    ),
                  ),
                  onPressed: () => _open(HomeQuestionnaireScreen(month: month)),
                  icon: const Icon(Icons.checklist_rounded),
                  label: const Text(QuestionnaireTexts.start),
                ),
              ],
              if (questionnaires.isNotEmpty) ...[
                const SizedBox(height: FollowUpStyle.padding),
                Text(
                  QuestionnaireTexts.previous,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: HomeStyle.primaryText,
                  ),
                ),
                for (final questionnaire in questionnaires)
                  _QuestionnaireRow(
                    questionnaire: questionnaire,
                    isStartingPoint: questionnaire == questionnaires.last,
                    onTap: () =>
                        _open(QuestionnaireAnswersScreen(id: questionnaire.id)),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.lastAnswer,
    required this.month,
    required this.today,
  });

  /// Null before the first time.
  final DateTime? lastAnswer;
  final DateTime? month;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final lastAnswer = this.lastAnswer;
    if (lastAnswer == null) {
      return FollowUpMutedText(QuestionnaireTexts.firstTime.current);
    }
    final dates = MaterialLocalizations.of(context);
    final month = this.month;
    return FollowUpMutedText(
      month == null
          ? QuestionnaireTexts.nextTime(
              dates.formatFullDate(
                QuestionnaireSchedule.nextOpening(today, lastAnswer),
              ),
            )
          : QuestionnaireTexts.monthIsOpen(dates.formatMonthYear(month)),
    );
  }
}

class _QuestionnaireRow extends StatelessWidget {
  const _QuestionnaireRow({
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

    return Column(
      children: [
        const Divider(color: FollowUpStyle.divider),
        // A Material of its own, so the touch effect shows on the panel.
        Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(FollowUpStyle.radius / 2),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: FollowUpStyle.minButtonHeight,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      isStartingPoint
                          ? '$month · ${QuestionnaireTexts.startingPoint}'
                          : month,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: HomeStyle.primaryText,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: FollowUpStyle.mutedText,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
