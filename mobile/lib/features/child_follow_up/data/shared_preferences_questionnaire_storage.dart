import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/home_questionnaire.dart';
import 'questionnaire_storage.dart';

/// Saves the parents' answers on the phone as one JSON list, so they are
/// still there the next time the app opens.
class SharedPreferencesQuestionnaireStorage implements QuestionnaireStorage {
  static const String _key = 'follow_up_home_questionnaires';

  @override
  Future<List<HomeQuestionnaire>> readAll() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_key);
    if (saved == null) return [];

    final list = jsonDecode(saved) as List<Object?>;
    return [
      for (final item in list)
        HomeQuestionnaire.fromJson(item! as Map<String, Object?>),
    ];
  }

  @override
  Future<void> writeAll(List<HomeQuestionnaire> questionnaires) async {
    final preferences = await SharedPreferences.getInstance();
    final list = [for (final item in questionnaires) item.toJson()];
    await preferences.setString(_key, jsonEncode(list));
  }
}
