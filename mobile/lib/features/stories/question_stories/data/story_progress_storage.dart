import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/story_progress.dart';

/// Where the stories keep the child's progress and answers.
///
/// The logic only knows this interface, so the storage can change later
/// without touching it.
abstract interface class StoryProgressStorage {
  Future<StoryProgress?> readProgress(String storyId);
  Future<void> writeProgress(String storyId, StoryProgress progress);

  /// The ids of the stories the child finished at least once.
  Future<Set<String>> readCompletedStories();
  Future<void> writeCompletedStories(Set<String> storyIds);

  Future<List<StoryAnswerRecord>> readAnswers();
  Future<void> addAnswer(StoryAnswerRecord record);
}

/// Saves on the phone with SharedPreferences. Deleting all the app's data
/// clears it too.
///
/// If something cannot be read, it gives empty values instead of failing,
/// so the child can still play (requirement 18.1).
class SharedPreferencesStoryProgressStorage implements StoryProgressStorage {
  static const String _progressPrefix = 'story_progress_v1_';
  static const String _completedKey = 'story_completed_v1';
  static const String _answersKey = 'story_answers_v1';

  @override
  Future<StoryProgress?> readProgress(String storyId) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString('$_progressPrefix$storyId');
      if (raw == null) return null;
      return StoryProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object catch (error) {
      debugPrint('Story progress could not be read: $error');
      return null;
    }
  }

  @override
  Future<void> writeProgress(String storyId, StoryProgress progress) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      '$_progressPrefix$storyId',
      jsonEncode(progress.toJson()),
    );
  }

  @override
  Future<Set<String>> readCompletedStories() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return (preferences.getStringList(_completedKey) ?? const []).toSet();
    } on Object catch (error) {
      debugPrint('Finished stories could not be read: $error');
      return {};
    }
  }

  @override
  Future<void> writeCompletedStories(Set<String> storyIds) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(_completedKey, storyIds.toList());
  }

  @override
  Future<List<StoryAnswerRecord>> readAnswers() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return [
        for (final raw in preferences.getStringList(_answersKey) ?? const [])
          StoryAnswerRecord.fromJson(jsonDecode(raw) as Map<String, dynamic>),
      ];
    } on Object catch (error) {
      debugPrint('Story answers could not be read: $error');
      return [];
    }
  }

  @override
  Future<void> addAnswer(StoryAnswerRecord record) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getStringList(_answersKey) ?? const [];
    await preferences.setStringList(_answersKey, [
      ...saved,
      jsonEncode(record.toJson()),
    ]);
  }
}
