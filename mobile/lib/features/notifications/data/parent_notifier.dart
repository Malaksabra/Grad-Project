import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../logic/reminder_planner.dart';
import '../notification_texts.dart';

/// Shows notifications to the parents. The rest of the app only knows this
/// interface, so the way of showing them can change (21.3).
abstract class ParentNotifier {
  /// Sets up the notifications. [onTap] runs with the reminder's kind when
  /// the parents tap one, also when the tap is what opened the app.
  Future<void> init({void Function(ReminderKind kind)? onTap});

  /// Asks the phone for permission to show notifications (Android 13+).
  /// Returns whether notifications are allowed.
  Future<bool> requestPermission();

  /// Shows [reminder] at its time.
  Future<void> schedule(PlannedReminder reminder);

  /// Shows [reminder] now.
  Future<void> showNow(PlannedReminder reminder);

  /// Removes every reminder of the app that was planned and not shown yet.
  Future<void> cancelAll();
}

/// Uses the phone's own notifications, with no internet (13.2, 20.1).
class LocalParentNotifier implements ParentNotifier {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  static const String _channelId = 'parent_reminders';

  // A calm notification for the parents only (13.1): the phone's normal
  // sound, no full-screen alert, and the text hidden on the lock screen.
  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      NotificationTexts.channelName,
      channelDescription: NotificationTexts.channelDescription,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      category: AndroidNotificationCategory.reminder,
      visibility: NotificationVisibility.private,
      enableVibration: false,
      icon: '@mipmap/ic_launcher',
    ),
  );

  void Function(ReminderKind kind)? _onTap;

  @override
  Future<void> init({void Function(ReminderKind kind)? onTap}) {
    if (onTap != null) _onTap = onTap;
    return _ready ??= _init();
  }

  void _tapped(String? payload) {
    for (final kind in ReminderKind.values) {
      if (kind.name == payload) _onTap?.call(kind);
    }
  }

  Future<void> _init() async {
    tz_data.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } on Object {
      // Unknown zone name: Egypt's time is the safest guess for this app.
      tz.setLocalLocation(tz.getLocation('Africa/Cairo'));
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (response) => _tapped(response.payload),
    );
    // The app was closed and the tap opened it.
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _tapped(launch!.notificationResponse?.payload);
    }
  }

  Future<void> _initialized() => _ready ?? init();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> requestPermission() async {
    await _initialized();
    final android = _android;
    if (android == null) return true;
    if (await android.areNotificationsEnabled() ?? false) return true;
    return await android.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> schedule(PlannedReminder reminder) async {
    await _initialized();
    await _plugin.zonedSchedule(
      id: reminder.id,
      title: reminder.title,
      body: reminder.body,
      scheduledDate: tz.TZDateTime.from(reminder.at, tz.local),
      notificationDetails: _details,
      // Not exact: a reminder a few minutes late is fine, and it needs no
      // extra permission (19.5).
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: reminder.kind.name,
    );
  }

  @override
  Future<void> showNow(PlannedReminder reminder) async {
    await _initialized();
    await _plugin.show(
      id: reminder.id,
      title: reminder.title,
      body: reminder.body,
      notificationDetails: _details,
      payload: reminder.kind.name,
    );
  }

  @override
  Future<void> cancelAll() async {
    await _initialized();
    await _plugin.cancelAllPendingNotifications();
  }
}

/// Remembers what it was asked, for tests.
class FakeParentNotifier implements ParentNotifier {
  final List<PlannedReminder> scheduled = [];
  final List<PlannedReminder> shown = [];
  bool isPermissionGranted = true;

  void Function(ReminderKind kind)? onTap;

  @override
  Future<void> init({void Function(ReminderKind kind)? onTap}) async {
    if (onTap != null) this.onTap = onTap;
  }

  @override
  Future<bool> requestPermission() async => isPermissionGranted;

  @override
  Future<void> schedule(PlannedReminder reminder) async =>
      scheduled.add(reminder);

  @override
  Future<void> showNow(PlannedReminder reminder) async => shown.add(reminder);

  @override
  Future<void> cancelAll() async => scheduled.clear();

  @visibleForTesting
  List<ReminderKind> get scheduledKinds => [
    for (final reminder in scheduled) reminder.kind,
  ];
}
