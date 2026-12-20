import '../models/home_questionnaire.dart';
import '../models/session_evaluation.dart';

/// The answers while the parents are still choosing them. Nothing is saved
/// until the last page.
class QuestionnaireDraft {
  QuestionnaireDraft.start({
    required DateTime month,
    required this.isStartingPoint,
  }) : _original = null,
       _month = month;

  QuestionnaireDraft.edit(
    HomeQuestionnaire questionnaire, {
    required this.isStartingPoint,
  }) : _original = questionnaire,
       _month = questionnaire.month,
       favorite = questionnaire.favorite,
       nextFocus = questionnaire.nextFocus,
       note = questionnaire.note {
    answers.addAll(questionnaire.answers);
    changes.addAll(questionnaire.changes);
  }

  /// The child may not have used the app yet, so the first time does not ask
  /// what they liked in it or how they compare with last month.
  final bool isStartingPoint;

  final HomeQuestionnaire? _original;
  final DateTime _month;

  final Map<HomeQuestion, int> answers = {};
  final Map<HomeSkill, HomeChange> changes = {};
  AppActivity? favorite;
  HomeSkill? nextFocus;
  String note = '';

  /// Every question of [skill] has an answer.
  bool isSkillDone(HomeSkill skill) =>
      (isStartingPoint || changes.containsKey(skill)) &&
      skill.questions.every(answers.containsKey);

  /// Every page is answered; only the note can stay empty.
  bool get isDone =>
      HomeSkill.values.every(isSkillDone) &&
      (isStartingPoint || favorite != null) &&
      nextFocus != null;

  HomeQuestionnaire build(DateTime now) {
    return HomeQuestionnaire(
      id: _original?.id ?? now.microsecondsSinceEpoch.toString(),
      month: _month,
      answeredOn: _original?.answeredOn ?? dateOnly(now),
      answers: {...answers},
      changes: {...changes},
      favorite: favorite,
      nextFocus: nextFocus,
      note: note.trim(),
    );
  }
}
