import 'package:flutter/material.dart';

import 'data/question_story_repository.dart';
import 'models/question_story_models.dart';
import 'question_stories_texts.dart';
import 'screens/question_story_screen.dart';

/// Opens a story from a card: loads it, then starts it. The cards only call
/// [open].
class QuestionStoryLauncher {
  QuestionStoryLauncher({QuestionStoryRepository? repository})
    : _repository = repository ?? AssetQuestionStoryRepository();

  final QuestionStoryRepository _repository;

  Future<void> open(BuildContext context, String storyId) async {
    final library = await _loadLibrary(context);
    if (library == null || !context.mounted) return;

    final story = library.storyById(storyId);
    if (story == null || !story.isReady) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuestionStoryScreen(
          story: story,
          myStoryTitle: library.myStoryTitle,
        ),
      ),
    );
  }

  /// Loads the stories, or shows a short message and returns null if the
  /// file cannot be read.
  Future<QuestionStoryLibrary?> _loadLibrary(BuildContext context) async {
    try {
      return await _repository.load();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(QuestionStoriesTexts.loadError)),
        );
      }
      return null;
    }
  }
}
