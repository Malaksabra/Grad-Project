import 'package:flutter/material.dart';

import 'logic/story_progress_tracker.dart';
import '../../social_situations/story_art.dart';
import 'models/question_story_models.dart';
import 'screens/coming_soon_screen.dart';
import 'screens/question_story_screen.dart';

/// Opens a story from its card: the "coming soon" page when it has no
/// content yet, or the story on the page where the child stopped today.
class QuestionStoryLauncher {
  QuestionStoryLauncher({StoryProgressTracker? tracker})
    : tracker = tracker ?? StoryProgressTracker();

  final StoryProgressTracker tracker;

  Future<void> openStory(
    BuildContext context, {
    required QuestionStoryLibrary library,
    required QuestionStory story,
  }) async {
    if (!story.isReady) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ComingSoonScreen(
            title: story.title,
            imagePath: story.cardImage,
            art: storyArt[story.id],
          ),
        ),
      );
      return;
    }

    final startStep = await tracker.startStep(
      story.id,
      stepCount: story.pages.length + story.practicePages.length,
    );
    if (!context.mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuestionStoryScreen(
          story: story,
          myStoryTitle: library.myStoryTitle,
          startStep: startStep,
          tracker: tracker,
        ),
      ),
    );
  }
}
