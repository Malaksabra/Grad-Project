import 'package:flutter/material.dart';

import '../../Home/home_style.dart';
import '../follow_up_style.dart';
import '../logic/questionnaire_draft.dart';
import '../models/home_questionnaire.dart';
import '../questionnaire_texts.dart';
import 'answer_options.dart';

/// The questions about one skill, then how it compares with last month
/// unless it is the first time.
class QuestionnaireSkillPage extends StatelessWidget {
  const QuestionnaireSkillPage({
    super.key,
    required this.skill,
    required this.draft,
    required this.onAnswer,
    required this.onChange,
  });

  final HomeSkill skill;
  final QuestionnaireDraft draft;
  final void Function(HomeQuestion question, int level) onAnswer;
  final void Function(HomeSkill skill, HomeChange change) onChange;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PageTitle(title: skill.label, hint: QuestionnaireTexts.intro.current),
        for (final question in skill.questions)
          _QuestionCard(
            title: question.text.current,
            child: AnswerOptions<int>(
              options: [
                for (final (level, label) in question.scale.labels.indexed)
                  AnswerOption(level, label),
              ],
              selected: draft.answers[question],
              onSelected: (level) => onAnswer(question, level),
            ),
          ),
        if (!draft.isStartingPoint)
          _QuestionCard(
            title: QuestionnaireTexts.changeQuestion,
            child: AnswerOptions<HomeChange>(
              perRow: 3,
              options: [
                for (final change in HomeChange.values)
                  AnswerOption(
                    change,
                    change.label,
                    icon: FollowUpStyle.changeIcon(change),
                    iconColor: FollowUpStyle.changeColor(change),
                  ),
              ],
              selected: draft.changes[skill],
              onSelected: (change) => onChange(skill, change),
            ),
          ),
      ],
    );
  }
}

/// What the child enjoyed, what to work on next, and an optional note.
class QuestionnaireLastPage extends StatelessWidget {
  const QuestionnaireLastPage({
    super.key,
    required this.draft,
    required this.note,
    required this.onFavorite,
    required this.onFocus,
    required this.onNote,
  });

  final QuestionnaireDraft draft;
  final TextEditingController note;
  final ValueChanged<AppActivity> onFavorite;
  final ValueChanged<HomeSkill> onFocus;
  final ValueChanged<String> onNote;

  static const int _noteMaxLength = 200;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _PageTitle(title: QuestionnaireTexts.lastPageTitle),
        if (!draft.isStartingPoint)
          _QuestionCard(
            title: QuestionnaireTexts.favoriteQuestion.current,
            child: AnswerOptions<AppActivity>(
              options: [
                for (final activity in AppActivity.values)
                  AnswerOption(activity, activity.label),
              ],
              selected: draft.favorite,
              onSelected: onFavorite,
            ),
          ),
        _QuestionCard(
          title: QuestionnaireTexts.focusQuestion,
          child: AnswerOptions<HomeSkill>(
            perRow: 1,
            options: [
              for (final skill in HomeSkill.values)
                AnswerOption(skill, skill.label),
            ],
            selected: draft.nextFocus,
            onSelected: onFocus,
          ),
        ),
        _QuestionCard(
          title: QuestionnaireTexts.noteQuestion,
          child: TextField(
            controller: note,
            onChanged: onNote,
            maxLength: _noteMaxLength,
            maxLines: 3,
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
        ),
      ],
    );
  }
}

class _PageTitle extends StatelessWidget {
  const _PageTitle({required this.title, this.hint});

  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: FollowUpStyle.spacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: textTheme.headlineSmall?.copyWith(
              fontFamily: HomeStyle.headingFont,
              fontWeight: FontWeight.w700,
              color: FollowUpStyle.card.title,
            ),
          ),
          if (hint case final hint?)
            Text(
              hint,
              style: textTheme.bodyMedium?.copyWith(
                color: FollowUpStyle.mutedText,
              ),
            ),
        ],
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: FollowUpStyle.spacing),
      child: Material(
        color: FollowUpStyle.sheetBackground,
        borderRadius: BorderRadius.circular(FollowUpStyle.radius),
        child: Padding(
          padding: const EdgeInsets.all(FollowUpStyle.padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: HomeStyle.primaryText,
                ),
              ),
              const SizedBox(height: FollowUpStyle.spacing),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
