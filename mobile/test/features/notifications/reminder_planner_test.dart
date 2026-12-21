import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/notifications/logic/reminder_planner.dart';

// Monday 21 December 2026. Its games week started on Saturday the 19th, so
// its Friday is the 25th.
final _monday = DateTime(2026, 12, 21, 10);

List<DateTime> _times(List<PlannedReminder> list, ReminderKind kind) => [
  for (final reminder in list)
    if (reminder.kind == kind) reminder.at,
];

void main() {
  group('weekly game reminder', () {
    test('every Friday evening while next week is not chosen', () {
      final plan = ReminderPlanner.plan(
        ReminderState(
          now: _monday,
          firstOpenedOn: DateTime(2026, 10, 1),
          lastQuestionnaireOn: DateTime(2026, 12, 1),
          isNextWeekGameChosen: false,
        ),
      );
      expect(_times(plan, ReminderKind.weeklyGame), [
        DateTime(2026, 12, 25, 19),
        DateTime(2027, 1, 1, 19),
        DateTime(2027, 1, 8, 19),
        DateTime(2027, 1, 15, 19),
      ]);
    });

    test('no reminder this Friday once the game is chosen', () {
      final plan = ReminderPlanner.plan(
        ReminderState(
          now: _monday,
          firstOpenedOn: DateTime(2026, 10, 1),
          lastQuestionnaireOn: DateTime(2026, 12, 1),
          isNextWeekGameChosen: true,
        ),
      );
      expect(
        _times(plan, ReminderKind.weeklyGame).first,
        DateTime(2027, 1, 1, 19),
      );
    });

    test('a Friday evening that already passed is skipped', () {
      final plan = ReminderPlanner.plan(
        ReminderState(
          now: DateTime(2026, 12, 25, 20),
          firstOpenedOn: DateTime(2026, 10, 1),
          lastQuestionnaireOn: DateTime(2026, 12, 1),
          isNextWeekGameChosen: false,
        ),
      );
      expect(
        _times(plan, ReminderKind.weeklyGame).first,
        DateTime(2027, 1, 1, 19),
      );
    });
  });

  group('first questionnaire', () {
    test('reminded twice in the first week when not answered', () {
      final plan = ReminderPlanner.plan(
        ReminderState(
          now: _monday,
          firstOpenedOn: DateTime(2026, 12, 21),
          lastQuestionnaireOn: null,
          isNextWeekGameChosen: false,
        ),
      );
      expect(_times(plan, ReminderKind.firstQuestionnaire), [
        DateTime(2026, 12, 24, 19),
        DateTime(2026, 12, 27, 19),
      ]);
      // The monthly reminders wait until the first week is over.
      final monthly = _times(plan, ReminderKind.monthlyQuestionnaire);
      expect(monthly.first, DateTime(2026, 12, 31, 19));
    });

    test('no first-week reminder once answered', () {
      final plan = ReminderPlanner.plan(
        ReminderState(
          now: _monday,
          firstOpenedOn: DateTime(2026, 12, 20),
          lastQuestionnaireOn: DateTime(2026, 12, 21),
          isNextWeekGameChosen: false,
        ),
      );
      expect(_times(plan, ReminderKind.firstQuestionnaire), isEmpty);
    });
  });

  group('monthly questionnaire', () {
    test('when it opens, on the last day, and once late', () {
      final plan = ReminderPlanner.plan(
        ReminderState(
          now: _monday,
          firstOpenedOn: DateTime(2026, 10, 1),
          lastQuestionnaireOn: DateTime(2026, 11, 28),
          isNextWeekGameChosen: false,
        ),
      );
      expect(_times(plan, ReminderKind.monthlyQuestionnaire).take(3), [
        DateTime(2026, 12, 25, 19),
        DateTime(2026, 12, 31, 19),
        DateTime(2027, 1, 4, 19),
      ]);
    });

    test('nothing more this month once answered', () {
      final plan = ReminderPlanner.plan(
        ReminderState(
          now: _monday,
          firstOpenedOn: DateTime(2026, 10, 1),
          lastQuestionnaireOn: DateTime(2026, 12, 26),
          isNextWeekGameChosen: false,
        ),
      );
      expect(
        _times(plan, ReminderKind.monthlyQuestionnaire).first,
        DateTime(2027, 1, 25, 19),
      );
    });
  });

  test('every reminder has its own id', () {
    final plan = ReminderPlanner.plan(
      ReminderState(
        now: _monday,
        firstOpenedOn: DateTime(2026, 12, 21),
        lastQuestionnaireOn: null,
        isNextWeekGameChosen: false,
      ),
    );
    final ids = [for (final reminder in plan) reminder.id];
    expect(ids.toSet().length, ids.length);
  });
}
