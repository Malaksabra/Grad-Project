import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/sign_progress.dart';

/// Where the signs keep the child's progress and answers.
///
/// The logic only knows this interface, so the storage can change later
/// without touching it.
abstract interface class SignProgressStorage {
  Future<SignProgress?> readProgress();
  Future<void> writeProgress(SignProgress progress);

  Future<List<SignAnswerRecord>> readAnswers();
  Future<void> addAnswer(SignAnswerRecord record);
}

/// Saves on the phone with SharedPreferences. Deleting all the app's data
/// clears it too.
///
/// If something cannot be read, it gives empty values instead of failing,
/// so the child can still play (requirement 18.1).
class SharedPreferencesSignProgressStorage implements SignProgressStorage {
  static const String _progressKey = 'sign_progress_v1';
  static const String _answersKey = 'sign_answers_v1';

  @override
  Future<SignProgress?> readProgress() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString(_progressKey);
      if (raw == null) return null;
      return SignProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object catch (error) {
      debugPrint('Sign progress could not be read: $error');
      return null;
    }
  }

  @override
  Future<void> writeProgress(SignProgress progress) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_progressKey, jsonEncode(progress.toJson()));
  }

  @override
  Future<List<SignAnswerRecord>> readAnswers() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return [
        for (final raw in preferences.getStringList(_answersKey) ?? const [])
          SignAnswerRecord.fromJson(jsonDecode(raw) as Map<String, dynamic>),
      ];
    } on Object catch (error) {
      debugPrint('Sign answers could not be read: $error');
      return [];
    }
  }

  @override
  Future<void> addAnswer(SignAnswerRecord record) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getStringList(_answersKey) ?? const [];
    await preferences.setStringList(_answersKey, [
      ...saved,
      jsonEncode(record.toJson()),
    ]);
  }
}
