import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/session_evaluation.dart';
import 'session_storage.dart';

/// Saves the session evaluations on the phone as one JSON list, so they are
/// still there the next time the app opens.
class SharedPreferencesSessionStorage implements SessionStorage {
  static const String _key = 'follow_up_session_evaluations';

  @override
  Future<List<SessionEvaluation>> readAll() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_key);
    if (saved == null) return [];

    final list = jsonDecode(saved) as List<Object?>;
    return [
      for (final item in list)
        SessionEvaluation.fromJson(item! as Map<String, Object?>),
    ];
  }

  @override
  Future<void> writeAll(List<SessionEvaluation> evaluations) async {
    final preferences = await SharedPreferences.getInstance();
    final list = [for (final evaluation in evaluations) evaluation.toJson()];
    await preferences.setString(_key, jsonEncode(list));
  }
}
