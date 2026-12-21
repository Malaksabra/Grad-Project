import '../../child_follow_up/logic/questionnaire_schedule.dart';
import '../../child_follow_up/models/session_evaluation.dart';
import '../../games/logic/day_key.dart';
import '../notification_texts.dart';

/// What a reminder is about. Each kind has its own range of ids, so one kind
/// can be cancelled without touching the others.
enum ReminderKind {
  weeklyGame(100),
  firstQuestionnaire(200),
  monthlyQuestionnaire(300),
  reportReady(400);

  const ReminderKind(this.firstId);

  final int firstId;

  /// Room for this many reminders of one kind.
  static const int maxPerKind = 50;

  /// All the ids the app may use, to cancel only its own reminders.
  static Iterable<int> get allIds sync* {
    for (final kind in values) {
      for (var i = 0; i < maxPerKind; i++) {
        yield kind.firstId + i;
      }
    }
  }
}

/// One notification to show to the parents at [at].
class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.kind,
    required this.at,
    required this.title,
    required this.body,
  });

  final int id;
  final ReminderKind kind;
  final DateTime at;
  final String title;
  final String body;

  @override
  String toString() => 'PlannedReminder($kind, $at)';
}

/// What the planner needs to know about the app today.
class ReminderState {
  const ReminderState({
    required this.now,
    required this.firstOpenedOn,
    required this.lastQuestionnaireOn,
    required this.isNextWeekGameChosen,
  });

  final DateTime now;

  /// The day the parents started using the app.
  final DateTime firstOpenedOn;

  /// The day of the latest questionnaire, or null if never answered.
  final DateTime? lastQuestionnaireOn;

  /// The parents already chose the game of next week (this week's Friday
  /// reminder is then not needed).
  final bool isNextWeekGameChosen;
}

/// Decides which reminders the parents get and when (13.2). It is plain
/// logic with no phone calls, so it can be tested on its own (21.5).
///
/// * Next week's game: every Friday evening, only if the parents have not
///   chosen it yet (10.4, 10.5). The games week starts on Saturday.
/// * The first questionnaire: the parents have one week from the first day
///   they used the app. They are reminded before the week ends, and only if
///   they have not answered yet.
/// * The monthly questionnaire: when it opens near the end of the month, on
///   the last day of the month, and once in the late days of the next month,
///   only while it is still waiting for answers (11.4).
///
/// Only the next few weeks are planned. The plan is made again every time
/// the app opens or goes to the background, so it follows what the parents
/// did.
class ReminderPlanner {
  const ReminderPlanner._();

  /// The hour of every reminder: the evening, when parents are free.
  static const int hour = 19;

  /// How many Fridays ahead are planned.
  static const int fridaysAhead = 4;

  /// How many month ends ahead are planned.
  static const int monthsAhead = 3;

  /// The days the parents have for the first questionnaire.
  static const int firstWeekDays = 7;

  /// Days after the first day of use with a reminder, and how many days are
  /// left then.
  static const List<int> firstWeekReminderDays = [3, 6];

  /// The day of the next month with the last reminder for the month before.
  static const int lateReminderDay = 4;

  static List<PlannedReminder> plan(ReminderState state) => [
    ..._weeklyGame(state),
    ..._firstQuestionnaire(state),
    ..._monthlyQuestionnaire(state),
  ];

  /// The notification shown when the AI monthly report is ready (11.3).
  static PlannedReminder reportReady(DateTime now) => PlannedReminder(
    id: ReminderKind.reportReady.firstId,
    kind: ReminderKind.reportReady,
    at: now,
    title: NotificationTexts.reportReadyTitle,
    body: NotificationTexts.reportReadyBody,
  );

  static DateTime _evening(DateTime day) =>
      DateTime(day.year, day.month, day.day, hour);

  static List<PlannedReminder> _weeklyGame(ReminderState state) {
    final saturday = DateTime.parse(weekKey(state.now));
    final reminders = <PlannedReminder>[];
    for (var week = 0; week < fridaysAhead; week++) {
      // This week's game choice only covers this week's Friday.
      if (week == 0 && state.isNextWeekGameChosen) continue;
      final friday = _evening(
        DateTime(saturday.year, saturday.month, saturday.day + 6 + week * 7),
      );
      if (!friday.isAfter(state.now)) continue;
      reminders.add(
        PlannedReminder(
          id: ReminderKind.weeklyGame.firstId + week,
          kind: ReminderKind.weeklyGame,
          at: friday,
          title: NotificationTexts.weeklyGameTitle,
          body: NotificationTexts.weeklyGameBody,
        ),
      );
    }
    return reminders;
  }

  static DateTime _firstWeekEnd(ReminderState state) {
    final first = dateOnly(state.firstOpenedOn);
    return DateTime(first.year, first.month, first.day + firstWeekDays);
  }

  static List<PlannedReminder> _firstQuestionnaire(ReminderState state) {
    if (state.lastQuestionnaireOn != null) return const [];
    final first = dateOnly(state.firstOpenedOn);
    final reminders = <PlannedReminder>[];
    for (var i = 0; i < firstWeekReminderDays.length; i++) {
      final offset = firstWeekReminderDays[i];
      final at = _evening(
        DateTime(first.year, first.month, first.day + offset),
      );
      if (!at.isAfter(state.now)) continue;
      reminders.add(
        PlannedReminder(
          id: ReminderKind.firstQuestionnaire.firstId + i,
          kind: ReminderKind.firstQuestionnaire,
          at: at,
          title: NotificationTexts.firstQuestionnaireTitle,
          body: NotificationTexts.firstQuestionnaireBody(
            firstWeekDays - offset,
          ),
        ),
      );
    }
    return reminders;
  }

  static List<PlannedReminder> _monthlyQuestionnaire(ReminderState state) {
    final reminders = <PlannedReminder>[];
    // While the first week is still running, the first-week reminders are
    // enough.
    final firstWeekEnd = _firstWeekEnd(state);
    var index = 0;
    for (var m = 0; m < monthsAhead; m++) {
      final month = DateTime(state.now.year, state.now.month + m);
      final lastDay = DateTime(month.year, month.month + 1, 0);
      final candidates = <(DateTime, String)>[
        (
          DateTime(month.year, month.month, lastDay.day - 6),
          NotificationTexts.monthlyQuestionnaireOpens,
        ),
        (lastDay, NotificationTexts.monthlyQuestionnaireLastDay),
        (
          DateTime(month.year, month.month + 1, lateReminderDay),
          NotificationTexts.monthlyQuestionnaireLate,
        ),
      ];
      for (final (day, body) in candidates) {
        final at = _evening(day);
        if (!at.isAfter(state.now)) continue;
        if (state.lastQuestionnaireOn == null && day.isBefore(firstWeekEnd)) {
          continue;
        }
        // Only while the questionnaire is open and not answered yet.
        final open = QuestionnaireSchedule.monthToAnswer(
          day,
          state.lastQuestionnaireOn,
        );
        if (open == null) continue;
        reminders.add(
          PlannedReminder(
            id: ReminderKind.monthlyQuestionnaire.firstId + index++,
            kind: ReminderKind.monthlyQuestionnaire,
            at: at,
            title: NotificationTexts.monthlyQuestionnaireTitle,
            body: body,
          ),
        );
      }
    }
    return reminders;
  }
}
