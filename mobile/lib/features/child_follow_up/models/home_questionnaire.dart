import '../../communication/gendered_text.dart';
import 'session_evaluation.dart';

/// The skills the parents are asked about at home. The first four are the
/// ones the specialist rates, so the monthly report can compare the views.
/// The last one covers the games, which the specialist does not rate.
enum HomeSkill {
  expressingNeeds(SessionSkill.expressingNeeds),
  emotionsAndSigns(SessionSkill.emotionsAndSigns),
  socialSkills(SessionSkill.socialSkills),
  routinesAndSelfReliance(SessionSkill.routinesAndSelfReliance),
  focusAndThinking(null);

  const HomeSkill(this.sessionSkill);

  /// The same skill in the specialist's form, or null if it is not there.
  final SessionSkill? sessionSkill;

  String get label => sessionSkill?.label ?? 'التركيز والتفكير';

  List<HomeQuestion> get questions => [
    for (final question in HomeQuestion.values)
      if (question.skill == this) question,
  ];
}

/// The choices of a question, from the lowest level to the highest.
enum AnswerScale {
  howOften(['لسه', 'أحيانًا', 'كتير', 'دايمًا']),
  focusTime([
    'أقل من 5 دقايق',
    'من 5 لـ 10 دقايق',
    'من 10 لـ 20 دقيقة',
    'أكتر من 20 دقيقة',
  ]);

  const AnswerScale(this.labels);

  final List<String> labels;
}

/// What the parents see the child do in daily life. Each question is about
/// something that can be seen, not about the app, so it shows whether what
/// the child learns here reaches real life.
enum HomeQuestion {
  asksForNeeds(
    HomeSkill.expressingNeeds,
    GenderedText(
      boy: 'بيطلب اللي عايزه بكلمة أو صورة أو إشارة؟',
      girl: 'بتطلب اللي عايزاه بكلمة أو صورة أو إشارة؟',
    ),
  ),
  showsPain(
    HomeSkill.expressingNeeds,
    GenderedText(
      boy: 'لو تعبان، بيعرّفكم فين بيوجعه؟',
      girl: 'لو تعبانة، بتعرّفكم فين بيوجعها؟',
    ),
  ),
  understandsSigns(
    HomeSkill.emotionsAndSigns,
    GenderedText(
      boy: 'بيفهم إشارات زي «تعالى» و«استنى»؟',
      girl: 'بتفهم إشارات زي «تعالي» و«استني»؟',
    ),
  ),
  noticesFeelings(
    HomeSkill.emotionsAndSigns,
    GenderedText(
      boy: 'بياخد باله لو حد زعلان أو فرحان؟',
      girl: 'بتاخد بالها لو حد زعلان أو فرحان؟',
    ),
  ),
  answersGreeting(
    HomeSkill.socialSkills,
    GenderedText(
      boy: 'بيرد لما حد يسلّم عليه؟',
      girl: 'بترد لما حد يسلّم عليها؟',
    ),
  ),
  playsWithOthers(
    HomeSkill.socialSkills,
    GenderedText(
      boy: 'بيلعب مع غيره ويستنى دوره؟',
      girl: 'بتلعب مع غيرها وتستنى دورها؟',
    ),
  ),
  followsRoutine(
    HomeSkill.routinesAndSelfReliance,
    GenderedText(
      boy: 'بيعمل خطوات يومه من غير ما تفكّروه كتير؟',
      girl: 'بتعمل خطوات يومها من غير ما تفكّروها كتير؟',
    ),
  ),
  caresForSelf(
    HomeSkill.routinesAndSelfReliance,
    GenderedText(
      boy: 'بيلبس أو يغسل سنانه لوحده؟',
      girl: 'بتلبس أو تغسل سنانها لوحدها؟',
    ),
  ),
  focusTime(
    HomeSkill.focusAndThinking,
    GenderedText(
      boy: 'بيفضل مركّز في نشاط واحد قد إيه؟',
      girl: 'بتفضل مركّزة في نشاط واحد قد إيه؟',
    ),
    scale: AnswerScale.focusTime,
  ),
  finishesActivity(
    HomeSkill.focusAndThinking,
    GenderedText(
      boy: 'بيكمّل النشاط اللي بدأه للآخر؟',
      girl: 'بتكمّل النشاط اللي بدأته للآخر؟',
    ),
  ),
  returnsToActivity(
    HomeSkill.focusAndThinking,
    GenderedText(
      boy: 'لو اتشتّت، بيرجع للي كان بيعمله؟',
      girl: 'لو اتشتّتت، بترجع للي كانت بتعمله؟',
    ),
  );

  const HomeQuestion(
    this.skill,
    this.text, {
    this.scale = AnswerScale.howOften,
  });

  final HomeSkill skill;
  final GenderedText text;
  final AnswerScale scale;
}

/// How a skill is at home, compared with the month before.
enum HomeChange {
  better('أحسن'),
  same('زي ما هو'),
  worse('أقل');

  const HomeChange(this.label);

  final String label;
}

/// The parts of the app the child can enjoy most.
enum AppActivity {
  whatIWant('أقول نفسي في إيه'),
  signs('الإشارات'),
  stories('القصص'),
  routines('الروتين'),
  games('الألعاب');

  const AppActivity(this.label);

  final String label;
}

/// The parents' answers for one month (requirement 11.4).
class HomeQuestionnaire {
  const HomeQuestionnaire({
    required this.id,
    required this.month,
    required this.answeredOn,
    required this.answers,
    required this.changes,
    this.favorite,
    this.nextFocus,
    this.note = '',
  });

  /// Built from the time it was first saved, so it never changes on edit.
  final String id;

  /// The first day of the month the answers are about.
  final DateTime month;

  /// The day it was first answered, without the time.
  final DateTime answeredOn;

  /// The place of the chosen answer in the question's scale. 0 is the lowest
  /// level, so a bigger number is always better.
  final Map<HomeQuestion, int> answers;

  final Map<HomeSkill, HomeChange> changes;
  final AppActivity? favorite;

  /// The skill the parents want to work on next month.
  final HomeSkill? nextFocus;

  final String note;

  Map<String, Object?> toJson() => {
    'id': id,
    'month': dateKey(month),
    'answeredOn': dateKey(answeredOn),
    'answers': {
      for (final entry in answers.entries) entry.key.name: entry.value,
    },
    'changes': {
      for (final entry in changes.entries) entry.key.name: entry.value.name,
    },
    'favorite': favorite?.name,
    'nextFocus': nextFocus?.name,
    'note': note,
  };

  /// Names and levels that are unknown (for example, from another version)
  /// are skipped instead of failing the whole list.
  factory HomeQuestionnaire.fromJson(Map<String, Object?> json) {
    final savedAnswers = json['answers'] as Map<String, Object?>? ?? {};
    final savedChanges = json['changes'] as Map<String, Object?>? ?? {};

    return HomeQuestionnaire(
      id: json['id'] as String,
      month: DateTime.parse(json['month'] as String),
      answeredOn: DateTime.parse(json['answeredOn'] as String),
      answers: {
        for (final question in HomeQuestion.values)
          if (savedAnswers[question.name] case final int level
              when level >= 0 && level < question.scale.labels.length)
            question: level,
      },
      changes: {
        for (final skill in HomeSkill.values)
          if (HomeChange.values.asNameMap()[savedChanges[skill.name]]
              case final change?)
            skill: change,
      },
      favorite: AppActivity.values.asNameMap()[json['favorite']],
      nextFocus: HomeSkill.values.asNameMap()[json['nextFocus']],
      note: json['note'] as String? ?? '',
    );
  }
}
