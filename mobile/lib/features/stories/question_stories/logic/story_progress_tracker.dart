import 'package:flutter/foundation.dart';

import '../../../../core/stars/stars_manager.dart';
import '../data/story_progress_storage.dart';
import '../models/story_progress.dart';

/// The rules for saving the child's way through the stories, with no UI.
///
/// - A story left in the middle goes on from the same page on the same
///   day, and starts again from the beginning on a new day (4.2).
/// - Every answered question is saved: correct on the first try, or after
///   trying again (11.1).
/// - Everything is saved as soon as it changes (18.4).
/// - In the parents' preview nothing is saved and the story starts from the
///   beginning (1.4).
class StoryProgressTracker {
  StoryProgressTracker({
    StoryProgressStorage? storage,
    DateTime Function() now = DateTime.now,
    bool Function()? isParentPreview,
  }) : _storage = storage ?? SharedPreferencesStoryProgressStorage(),
       _now = now,
       _isParentPreview =
           isParentPreview ?? (() => StarsManager.instance.isParentPreview);

  final StoryProgressStorage _storage;
  final DateTime Function() _now;
  final bool Function() _isParentPreview;

  String get _today {
    final now = _now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return '${now.year}-$month-$day';
  }

  /// The page to open [storyId] on: where the child stopped today, or 0.
  Future<int> startStep(String storyId, {required int stepCount}) async {
    if (_isParentPreview()) return 0;
    final progress = await _storage.readProgress(storyId);
    if (progress == null ||
        progress.day != _today ||
        progress.isCompleted ||
        progress.step < 0 ||
        progress.step >= stepCount) {
      return 0;
    }
    return progress.step;
  }

  /// Saves that the child reached [step] of [storyId].
  Future<void> reachStep(String storyId, int step) => _save(
    () => _storage.writeProgress(
      storyId,
      StoryProgress(day: _today, step: step, isCompleted: false),
    ),
  );

  /// Saves one answered question of [storyId].
  Future<void> recordAnswer(
    String storyId,
    int step, {
    required bool isFirstTry,
  }) => _save(
    () => _storage.addAnswer(
      StoryAnswerRecord(
        storyId: storyId,
        step: step,
        day: _today,
        isFirstTry: isFirstTry,
      ),
    ),
  );

  /// Saves that the child finished [storyId]. Opening it again starts from
  /// the beginning.
  Future<void> completeStory(String storyId) => _save(() async {
    await _storage.writeProgress(
      storyId,
      StoryProgress(day: _today, step: 0, isCompleted: true),
    );
    final completed = await _storage.readCompletedStories();
    if (completed.add(storyId)) {
      await _storage.writeCompletedStories(completed);
    }
  });

  /// How many of [storyIds] the child finished at least once.
  Future<int> completedCount(Iterable<String> storyIds) async {
    final completed = await _storage.readCompletedStories();
    return storyIds.where(completed.contains).length;
  }

  // Saving never stops the child: if it fails, the story goes on.
  Future<void> _save(Future<void> Function() write) async {
    if (_isParentPreview()) return;
    try {
      await write();
    } on Object catch (error) {
      debugPrint('Story progress could not be saved: $error');
    }
  }
}
