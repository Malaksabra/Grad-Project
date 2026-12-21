import 'package:flutter/widgets.dart';

import '../child_follow_up/logic/home_questionnaires.dart';
import '../games/data/games_plan_storage.dart';
import '../games/logic/day_key.dart';
import 'data/notification_preferences.dart';
import 'data/parent_notifier.dart';
import 'logic/reminder_planner.dart';
import 'notification_tap_router.dart';

/// The parents' notifications (group 13), in one place.
///
/// Call [start] once when the app starts. After that it plans the reminders
/// again whenever the app opens or goes to the background, and whenever the
/// parents answer a questionnaire, so the reminders always follow what the
/// parents already did: a chosen game or an answered questionnaire cancels
/// its reminder.
class ParentNotifications extends ChangeNotifier with WidgetsBindingObserver {
  ParentNotifications({
    required ParentNotifier notifier,
    required NotificationPreferences preferences,
    required GamesPlanStorage gamesPlan,
    required HomeQuestionnaires questionnaires,
    DateTime Function()? now,
  }) : _notifier = notifier,
       _preferences = preferences,
       _gamesPlan = gamesPlan,
       _questionnaires = questionnaires,
       _now = now ?? DateTime.now;

  static final ParentNotifications instance = ParentNotifications(
    notifier: LocalParentNotifier(),
    preferences: SharedPreferencesNotificationPreferences(),
    gamesPlan: SharedPreferencesGamesPlanStorage(),
    questionnaires: HomeQuestionnaires.instance,
  );

  final ParentNotifier _notifier;
  final NotificationPreferences _preferences;
  final GamesPlanStorage _gamesPlan;
  final HomeQuestionnaires _questionnaires;
  final DateTime Function() _now;

  bool _isEnabled = true;
  bool _isStarted = false;
  Future<void>? _syncing;
  bool _syncAgain = false;

  /// Whether the parents want notifications (13.3).
  bool get isEnabled => _isEnabled;

  /// Reads the saved choice, plans the reminders, and starts following the
  /// app. Never throws: the app works the same without notifications.
  Future<void> start() async {
    if (_isStarted) return;
    _isStarted = true;
    WidgetsBinding.instance.addObserver(this);
    _questionnaires.addListener(_onQuestionnairesChanged);
    try {
      await _notifier.init(onTap: NotificationTapRouter.open);
      _isEnabled = await _preferences.isEnabled();
      // Saves the first day of use the first time the app starts.
      await _preferences.firstOpenedOn(_now());
      notifyListeners();
      // On the first launch the parents are the ones setting the app up, so
      // the phone asks them. Once answered, Android does not ask again.
      await askPermissionIfOn();
      await _questionnaires.load();
    } on Object {
      // Notifications are extra help; the app goes on without them.
    }
    await sync();
  }

  /// The parents turn notifications on or off. Turning them on asks the
  /// phone for permission. Returns false if the phone refused it.
  Future<bool> setEnabled(bool isEnabled) async {
    var isAllowed = true;
    if (isEnabled) {
      try {
        isAllowed = await _notifier.requestPermission();
      } on Object {
        isAllowed = false;
      }
    }
    _isEnabled = isEnabled;
    notifyListeners();
    try {
      await _preferences.setEnabled(isEnabled);
    } on Object {
      // The choice still works until the app closes.
    }
    await sync();
    return isAllowed;
  }

  /// Asks for the permission once, when the parents keep notifications on.
  Future<void> askPermissionIfOn() async {
    if (!_isEnabled) return;
    try {
      await _notifier.requestPermission();
    } on Object {
      // Nothing to do: the parents can allow it later from the settings.
    }
  }

  /// Tells the parents the AI monthly report is ready (11.3, 13.2). Call it
  /// when the report arrives.
  Future<void> showReportReady() async {
    if (!_isEnabled) return;
    try {
      await _notifier.showNow(ReminderPlanner.reportReady(_now()));
    } on Object {
      // The report is still there on the follow-up page.
    }
  }

  /// Plans all the reminders again from what is saved now. Calls that come
  /// while one is running are joined into one more run after it.
  Future<void> sync() {
    if (_syncing != null) {
      _syncAgain = true;
      return _syncing!;
    }
    return _syncing = _runSync();
  }

  Future<void> _runSync() async {
    try {
      do {
        _syncAgain = false;
        await _planAll();
      } while (_syncAgain);
    } finally {
      _syncing = null;
    }
  }

  Future<void> _planAll() async {
    try {
      await _notifier.cancelAll();
      if (!_isEnabled) return;
      final reminders = ReminderPlanner.plan(await _state());
      for (final reminder in reminders) {
        await _notifier.schedule(reminder);
      }
    } on Object {
      // A reminder that cannot be planned is skipped; the app still works.
    }
  }

  Future<ReminderState> _state() async {
    final now = _now();
    var isGameChosen = false;
    try {
      final plan = await _gamesPlan.read();
      // A plan saved in an earlier week says nothing about this week.
      isGameChosen =
          plan != null &&
          plan.weekKey == weekKey(now) &&
          plan.nextWeekGame != null;
    } on Object {
      // Unreadable: treated as not chosen, so the parents are reminded.
    }
    return ReminderState(
      now: now,
      firstOpenedOn: await _preferences.firstOpenedOn(now),
      lastQuestionnaireOn:
          _questionnaires.questionnaires.firstOrNull?.answeredOn,
      isNextWeekGameChosen: isGameChosen,
    );
  }

  void _onQuestionnairesChanged() => sync();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // On leaving the app, the parents may have just chosen the game; on
    // coming back, a new day or week may have started.
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.resumed) {
      sync();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _questionnaires.removeListener(_onQuestionnairesChanged);
    super.dispose();
  }
}
