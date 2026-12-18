import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/stars/stars_manager.dart';
import '../logic/routine_day_progress.dart';

/// Where the morning schedule keeps today's progress.
///
/// The screens only know this interface, so the storage can change later
/// without touching them (requirement 21.3).
abstract interface class RoutineProgressStorage {
  /// Today's progress; a fresh one on a new day (requirement 4.2).
  Future<RoutineDayProgress> readToday();

  /// Saved as soon as it changes (requirement 18.4).
  Future<void> write(RoutineDayProgress progress);
}

/// Saves on the phone with SharedPreferences.
///
/// If it cannot be read, the schedule starts from the beginning instead of
/// failing (requirement 18.1). Nothing is saved while the parent previews
/// the activity (requirement 1.4).
class SharedPreferencesRoutineProgressStorage
    implements RoutineProgressStorage {
  const SharedPreferencesRoutineProgressStorage();

  static const String _key = 'routine_day_progress_v1';

  @override
  Future<RoutineDayProgress> readToday() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString(_key);
      if (raw == null) return RoutineDayProgress.today();
      final saved = RoutineDayProgress.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      return saved.isToday() ? saved : RoutineDayProgress.today();
    } on Object catch (error) {
      debugPrint('Routine progress could not be read: $error');
      return RoutineDayProgress.today();
    }
  }

  @override
  Future<void> write(RoutineDayProgress progress) async {
    if (StarsManager.instance.isParentPreview) return;
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_key, jsonEncode(progress.toJson()));
    } on Object catch (error) {
      debugPrint('Routine progress could not be saved: $error');
    }
  }
}
