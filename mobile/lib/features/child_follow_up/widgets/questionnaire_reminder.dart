import 'package:flutter/material.dart';

import '../../Home/home_style.dart';
import '../follow_up_style.dart';
import '../logic/home_questionnaires.dart';
import '../models/session_evaluation.dart';
import '../questionnaire_texts.dart';
import '../screens/home_questionnaire_screen.dart';

/// A small reminder on the parent Home screen while the questionnaire waits
/// for answers: until the first time, then around the end of each month. It
/// takes no space the rest of the time.
class QuestionnaireReminder extends StatefulWidget {
  const QuestionnaireReminder({super.key, this.today});

  /// Leave empty for the real day. Tests pass a fixed one.
  final DateTime? today;

  @override
  State<QuestionnaireReminder> createState() => _QuestionnaireReminderState();
}

class _QuestionnaireReminderState extends State<QuestionnaireReminder> {
  final HomeQuestionnaires _saved = HomeQuestionnaires.instance;

  @override
  void initState() {
    super.initState();
    _saved.load();
  }

  void _open(DateTime month) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HomeQuestionnaireScreen(month: month),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const colors = FollowUpStyle.card;

    return ListenableBuilder(
      listenable: _saved,
      builder: (context, _) {
        final month = _saved.monthToAnswer(
          widget.today ?? dateOnly(DateTime.now()),
        );
        final isFirstTime = _saved.needsStartingPoint;
        // An empty list that is not the first time is still being read.
        final isWaiting = isFirstTime || _saved.questionnaires.isNotEmpty;
        if (month == null || !isWaiting) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.only(bottom: HomeStyle.cardSpacing),
          child: Material(
            color: colors.background,
            borderRadius: BorderRadius.circular(FollowUpStyle.radius),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _open(month),
              child: Padding(
                padding: const EdgeInsets.all(FollowUpStyle.padding),
                child: Row(
                  children: [
                    Icon(Icons.checklist_rounded, color: colors.accent),
                    const SizedBox(width: FollowUpStyle.spacing),
                    Expanded(
                      child: Text(
                        isFirstTime
                            ? QuestionnaireTexts.reminder.current
                            : QuestionnaireTexts.monthReminder(
                                MaterialLocalizations.of(
                                  context,
                                ).formatMonthYear(month),
                              ),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontFamily: HomeStyle.bodyFont,
                          fontWeight: FontWeight.w600,
                          color: colors.title,
                        ),
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: colors.title),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
