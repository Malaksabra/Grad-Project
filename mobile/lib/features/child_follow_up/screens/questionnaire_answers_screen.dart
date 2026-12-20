import 'package:flutter/material.dart';

import '../../Home/home_style.dart';
import '../follow_up_style.dart';
import '../logic/home_questionnaires.dart';
import '../models/home_questionnaire.dart';
import '../questionnaire_texts.dart';
import '../widgets/follow_up_panel.dart';
import 'home_questionnaire_screen.dart';

/// The saved answers of one questionnaire, each next to the answer of the
/// time before when it is different.
class QuestionnaireAnswersScreen extends StatelessWidget {
  const QuestionnaireAnswersScreen({super.key, required this.id});

  final String id;

  void _edit(BuildContext context, HomeQuestionnaire questionnaire) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            HomeQuestionnaireScreen.edit(questionnaire: questionnaire),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final saved = HomeQuestionnaires.instance;
    return ListenableBuilder(
      listenable: saved,
      builder: (context, _) {
        final questionnaire = saved.questionnaires
            .where((item) => item.id == id)
            .firstOrNull;
        // All the data can be deleted while this page is open.
        if (questionnaire == null) return const Scaffold();

        return Scaffold(
          backgroundColor: HomeStyle.screenBackground,
          appBar: AppBar(
            backgroundColor: HomeStyle.appBarBackground,
            scrolledUnderElevation: 0,
            centerTitle: true,
            title: Text(
              MaterialLocalizations.of(
                context,
              ).formatMonthYear(questionnaire.month),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontFamily: HomeStyle.headingFont,
                fontWeight: FontWeight.w700,
                color: HomeStyle.primaryText,
              ),
            ),
            actions: [
              IconButton(
                tooltip: QuestionnaireTexts.edit,
                onPressed: () => _edit(context, questionnaire),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          body: _AnswersList(
            questionnaire: questionnaire,
            previous: saved.before(questionnaire),
          ),
        );
      },
    );
  }
}

class _AnswersList extends StatelessWidget {
  const _AnswersList({required this.questionnaire, required this.previous});

  final HomeQuestionnaire questionnaire;
  final HomeQuestionnaire? previous;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(HomeStyle.screenPadding),
      children: [
        if (previous == null) ...[
          const FollowUpMutedText(QuestionnaireTexts.startingPoint),
          const SizedBox(height: FollowUpStyle.spacing),
        ],
        for (final skill in HomeSkill.values) ...[
          FollowUpPanel(
            icon: Icons.home_outlined,
            title: skill.label,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final question in skill.questions)
                  if (questionnaire.answers[question] case final level?)
                    _AnswerLine(
                      question: question,
                      level: level,
                      previousLevel: previous?.answers[question],
                    ),
                if (questionnaire.changes[skill] case final change?)
                  _LabelAndText(
                    QuestionnaireTexts.generalChange,
                    change.label,
                    change: change,
                  ),
              ],
            ),
          ),
          const SizedBox(height: FollowUpStyle.spacing),
        ],
        FollowUpPanel(
          icon: Icons.favorite_border_rounded,
          title: QuestionnaireTexts.lastPageTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (questionnaire.favorite case final favorite?)
                _LabelAndText(QuestionnaireTexts.favorite, favorite.label),
              if (questionnaire.nextFocus case final focus?)
                _LabelAndText(QuestionnaireTexts.nextFocus, focus.label),
              if (questionnaire.note.isNotEmpty)
                _LabelAndText(QuestionnaireTexts.note, questionnaire.note),
            ],
          ),
        ),
        const SizedBox(height: FollowUpStyle.spacing),
        const FollowUpMutedText(QuestionnaireTexts.notDiagnosis),
      ],
    );
  }
}

class _AnswerLine extends StatelessWidget {
  const _AnswerLine({
    required this.question,
    required this.level,
    required this.previousLevel,
  });

  final HomeQuestion question;
  final int level;
  final int? previousLevel;

  @override
  Widget build(BuildContext context) {
    final labels = question.scale.labels;
    final previousLevel = this.previousLevel;
    if (previousLevel == null) {
      return _LabelAndText(question.text.current, labels[level]);
    }
    return _LabelAndText(
      question.text.current,
      labels[level],
      change: switch (level.compareTo(previousLevel)) {
        > 0 => HomeChange.better,
        < 0 => HomeChange.worse,
        _ => HomeChange.same,
      },
      footer: level == previousLevel
          ? null
          : QuestionnaireTexts.before(labels[previousLevel]),
    );
  }
}

class _LabelAndText extends StatelessWidget {
  const _LabelAndText(this.label, this.text, {this.change, this.footer});

  final String label;
  final String text;

  /// The direction shown next to the text, or null for no icon.
  final HomeChange? change;

  final String? footer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: FollowUpStyle.spacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FollowUpMutedText(label),
          Row(
            children: [
              if (change case final change?) ...[
                Icon(
                  FollowUpStyle.changeIcon(change),
                  semanticLabel: change.label,
                  size: 20,
                  color: FollowUpStyle.changeColor(change),
                ),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: HomeStyle.primaryText,
                  ),
                ),
              ),
            ],
          ),
          if (footer case final footer?) FollowUpMutedText(footer),
        ],
      ),
    );
  }
}
