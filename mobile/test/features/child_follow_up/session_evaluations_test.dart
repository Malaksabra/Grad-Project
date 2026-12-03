import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/child_follow_up/data/session_storage.dart';
import 'package:grad_project/features/child_follow_up/follow_up_texts.dart';
import 'package:grad_project/features/child_follow_up/logic/session_evaluations.dart';
import 'package:grad_project/features/child_follow_up/models/session_evaluation.dart';

SessionEvaluation _evaluation(String id, DateTime date) => SessionEvaluation(
  id: id,
  date: date,
  ratings: const {SessionSkill.expressingNeeds: SkillRating.improved},
);

void main() {
  test('keeps the newest session first and saves it', () async {
    final storage = InMemorySessionStorage();
    final sessions = SessionEvaluations(storage);
    await sessions.load();

    await sessions.save(_evaluation('1', DateTime(2026, 11, 20)));
    await sessions.save(_evaluation('2', DateTime(2026, 12, 1)));

    expect(sessions.lastSession?.id, '2');
    expect((await storage.readAll()).length, 2);
  });

  test('editing replaces the evaluation with the same id', () async {
    final sessions = SessionEvaluations(InMemorySessionStorage());
    await sessions.save(_evaluation('1', DateTime(2026, 11, 20)));
    await sessions.save(_evaluation('1', DateTime(2026, 11, 21)));

    expect(sessions.evaluations.length, 1);
    expect(sessions.lastSession?.date, DateTime(2026, 11, 21));
  });

  test('delete removes the evaluation', () async {
    final sessions = SessionEvaluations(InMemorySessionStorage());
    await sessions.save(_evaluation('1', DateTime(2026, 11, 20)));
    await sessions.delete('1');

    expect(sessions.lastSession, isNull);
  });

  test('json keeps only the day of the session', () {
    final original = SessionEvaluation(
      id: '7',
      date: DateTime(2026, 12, 2),
      ratings: const {SessionSkill.socialSkills: SkillRating.same},
      cooperation: ChildCooperation.good,
      homeFocus: const {SessionSkill.emotionsAndSigns},
      note: 'كويس',
    );

    final json = original.toJson();
    final copy = SessionEvaluation.fromJson(json);

    expect(json['date'], '2026-12-02');
    expect(copy.date, DateTime(2026, 12, 2));
    expect(copy.ratings, original.ratings);
    expect(copy.cooperation, ChildCooperation.good);
    expect(copy.homeFocus, original.homeFocus);
  });

  test('last session line counts days from the session date', () {
    final today = DateTime(2026, 12, 2);
    expect(
      FollowUpTexts.lastSessionLine(null, today),
      'لسه مفيش تقييمات جلسات',
    );
    expect(FollowUpTexts.lastSessionLine(today, today), 'آخر جلسة: النهارده');
    expect(
      FollowUpTexts.lastSessionLine(DateTime(2026, 11, 28), today),
      'آخر جلسة: من 4 أيام',
    );
  });
}
