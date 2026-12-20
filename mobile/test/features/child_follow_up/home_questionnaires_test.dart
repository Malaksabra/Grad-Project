import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/child_follow_up/data/questionnaire_storage.dart';
import 'package:grad_project/features/child_follow_up/data/shared_preferences_questionnaire_storage.dart';
import 'package:grad_project/features/child_follow_up/logic/home_questionnaires.dart';
import 'package:grad_project/features/child_follow_up/logic/questionnaire_schedule.dart';
import 'package:grad_project/features/child_follow_up/models/home_questionnaire.dart';
import 'package:grad_project/features/child_follow_up/models/session_evaluation.dart';
import 'package:shared_preferences/shared_preferences.dart';

HomeQuestionnaire makeQuestionnaire(String id, DateTime answeredOn) {
  return HomeQuestionnaire(
    id: id,
    month: DateTime(answeredOn.year, answeredOn.month),
    answeredOn: answeredOn,
    answers: const {HomeQuestion.focusTime: 1},
    changes: const {HomeSkill.focusAndThinking: HomeChange.better},
    favorite: AppActivity.games,
    nextFocus: HomeSkill.socialSkills,
    note: 'بدأ يسلّم',
  );
}

void main() {
  test('the skills cover every skill the specialist rates', () {
    expect(
      HomeSkill.values.map((skill) => skill.sessionSkill).nonNulls,
      SessionSkill.values,
    );
  });

  test('every skill has questions', () {
    for (final skill in HomeSkill.values) {
      expect(skill.questions.length, greaterThanOrEqualTo(2));
    }
  });

  group('schedule', () {
    DateTime? month(DateTime today, [DateTime? lastAnswer]) =>
        QuestionnaireSchedule.monthToAnswer(today, lastAnswer);

    test('the first time is open on any day', () {
      expect(month(DateTime(2026, 12, 15)), DateTime(2026, 12));
      expect(month(DateTime(2027, 1, 3)), DateTime(2027));
    });

    test('then it is closed until the last week of the month', () {
      final first = DateTime(2026, 12, 5);
      expect(month(DateTime(2026, 12, 24), first), isNull);
      expect(
        QuestionnaireSchedule.nextOpening(DateTime(2026, 12, 24), first),
        DateTime(2026, 12, 25),
      );
      expect(month(DateTime(2026, 12, 25), first), DateTime(2026, 12));
      expect(month(DateTime(2026, 12, 31), first), DateTime(2026, 12));
    });

    test('late parents have one more week, across the year', () {
      final first = DateTime(2026, 12, 5);
      expect(month(DateTime(2027, 1, 7), first), DateTime(2026, 12));
      expect(month(DateTime(2027, 1, 8), first), isNull);
    });

    test('it is asked once for each month', () {
      final answered = DateTime(2026, 12, 26);
      expect(month(DateTime(2026, 12, 28), answered), isNull);
      expect(month(DateTime(2027, 1, 3), answered), isNull);
      expect(
        QuestionnaireSchedule.nextOpening(DateTime(2026, 12, 28), answered),
        DateTime(2027, 1, 25),
      );
      expect(month(DateTime(2027, 1, 25), answered), DateTime(2027));
    });

    test('a first time near the end of the month waits for the next one', () {
      final first = DateTime(2026, 12, 20);
      expect(month(DateTime(2026, 12, 25), first), isNull);
      expect(month(DateTime(2027, 1, 3), first), isNull);
      expect(
        QuestionnaireSchedule.nextOpening(DateTime(2026, 12, 20), first),
        DateTime(2027, 1, 25),
      );
    });

    test('late answers do not skip the month after', () {
      final late = DateTime(2027, 2, 7);
      expect(month(DateTime(2027, 2, 22), late), DateTime(2027, 2));
    });

    test('february opens in its own last week', () {
      final answered = DateTime(2027, 1, 30);
      expect(month(DateTime(2027, 2, 21), answered), isNull);
      expect(month(DateTime(2027, 2, 22), answered), DateTime(2027, 2));
    });
  });

  group('saving', () {
    test('keeps the newest first and knows the one before', () async {
      final saved = HomeQuestionnaires(InMemoryQuestionnaireStorage());
      final old = makeQuestionnaire('1', DateTime(2026, 11, 28));
      final recent = makeQuestionnaire('2', DateTime(2026, 12, 28));
      await saved.save(recent);
      await saved.save(old);

      expect(saved.questionnaires, [recent, old]);
      expect(saved.before(recent), old);
      expect(saved.before(old), isNull);
    });

    test('an edit replaces the answers', () async {
      final saved = HomeQuestionnaires(InMemoryQuestionnaireStorage());
      await saved.save(makeQuestionnaire('1', DateTime(2026, 12, 1)));
      await saved.save(makeQuestionnaire('1', DateTime(2026, 12, 1)));

      expect(saved.questionnaires, hasLength(1));
    });

    test('the answers are still there after the app closes', () async {
      SharedPreferences.setMockInitialValues({});
      final questionnaire = makeQuestionnaire('1', DateTime(2026, 12, 28));
      await HomeQuestionnaires(
        SharedPreferencesQuestionnaireStorage(),
      ).save(questionnaire);

      final reopened = HomeQuestionnaires(
        SharedPreferencesQuestionnaireStorage(),
      );
      await reopened.load();

      expect(reopened.questionnaires.single.toJson(), questionnaire.toJson());
    });

    test('unknown answers are skipped, the rest is kept', () {
      final json =
          jsonDecode(
                jsonEncode(
                  makeQuestionnaire('1', DateTime(2026, 12, 28)).toJson(),
                ),
              )
              as Map<String, Object?>;
      json['answers'] = {'focusTime': 9, 'removed': 1, 'asksForNeeds': 2};
      json['changes'] = {'socialSkills': 'removed'};
      json['favorite'] = 'removed';

      final read = HomeQuestionnaire.fromJson(json);

      expect(read.answers, {HomeQuestion.asksForNeeds: 2});
      expect(read.changes, isEmpty);
      expect(read.favorite, isNull);
      expect(read.nextFocus, HomeSkill.socialSkills);
    });
  });
}
