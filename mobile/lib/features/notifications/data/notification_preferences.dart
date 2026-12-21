import 'package:shared_preferences/shared_preferences.dart';

import '../../child_follow_up/models/session_evaluation.dart';

/// What the notifications keep on the phone: whether the parents turned
/// them on (13.3), and the first day the app was used, which starts the
/// week of the first questionnaire.
///
/// These keys live with the app's other settings, so deleting all the data
/// (2.8) clears them too and the app starts again from its first day.
abstract class NotificationPreferences {
  /// On unless the parents turned it off.
  Future<bool> isEnabled();

  Future<void> setEnabled(bool isEnabled);

  /// The first day the app was used. Saves [today] if it was never saved.
  Future<DateTime> firstOpenedOn(DateTime today);
}

class SharedPreferencesNotificationPreferences
    implements NotificationPreferences {
  static const String _enabledKey = 'notifications_enabled';
  static const String _firstOpenedKey = 'notifications_first_opened_on';

  @override
  Future<bool> isEnabled() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_enabledKey) ?? true;
  }

  @override
  Future<void> setEnabled(bool isEnabled) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_enabledKey, isEnabled);
  }

  @override
  Future<DateTime> firstOpenedOn(DateTime today) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = DateTime.tryParse(
      preferences.getString(_firstOpenedKey) ?? '',
    );
    if (saved != null) return saved;
    final day = dateOnly(today);
    await preferences.setString(_firstOpenedKey, day.toIso8601String());
    return day;
  }
}

/// Keeps everything in memory, for tests.
class InMemoryNotificationPreferences implements NotificationPreferences {
  InMemoryNotificationPreferences({this.enabled = true, this.firstOpened});

  bool enabled;
  DateTime? firstOpened;

  @override
  Future<bool> isEnabled() async => enabled;

  @override
  Future<void> setEnabled(bool isEnabled) async => enabled = isEnabled;

  @override
  Future<DateTime> firstOpenedOn(DateTime today) async =>
      firstOpened ??= dateOnly(today);
}
