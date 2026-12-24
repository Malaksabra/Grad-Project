import 'package:flutter/foundation.dart';

import '../../core/stars/stars_manager.dart';
import '../communication/signs_data.dart';
import '../daily_routines/routine_model.dart';
import '../stories/question_stories/data/question_story_repository.dart';
import '../stories/question_stories/logic/story_progress_tracker.dart';

enum HomeSection { communication, dailyRoutine, socialSituations }

/// How much of each section the child finished. The parents' home page and
/// the section's own page both read it, so they always show the same numbers.
///
/// - Signs, routines and self-reliance count what was finished today, from
///   the same records as the stars, and start again on a new day.
/// - Stories count every story the child ever finished, like their page.
class HomeProgress extends ChangeNotifier {
  HomeProgress._() {
    // Lives as long as the app, so it never stops listening.
    StarsManager.instance.addListener(notifyListeners);
  }

  static final HomeProgress instance = HomeProgress._();

  int _finishedStories = 0;
  int _readyStories = 0;

  /// Reads the stories. The other sections are always up to date.
  Future<void> load() async {
    try {
      final library = await AssetQuestionStoryRepository().load();
      final ids = library.readyStories.map((story) => story.id).toList();
      _finishedStories = await StoryProgressTracker().completedCount(ids);
      _readyStories = ids.length;
      notifyListeners();
    } on Object catch (error) {
      debugPrint('Story progress could not be read: $error');
    }
  }

  int completedOf(HomeSection section) {
    final stars = StarsManager.instance;
    return switch (section) {
      HomeSection.communication => stars.doneToday(StarUnitType.signSituation),
      HomeSection.dailyRoutine =>
        stars.doneToday(StarUnitType.routine) +
            stars.doneToday(StarUnitType.selfReliance),
      HomeSection.socialSituations => _finishedStories,
    };
  }

  int totalOf(HomeSection section) => switch (section) {
    HomeSection.communication => signSituations.length,
    // Each one is a routine in the morning and a self-reliance activity.
    HomeSection.dailyRoutine => morningRoutinesData.length * 2,
    HomeSection.socialSituations => _readyStories,
  };

  /// From 0 to 1.
  double shareOf(HomeSection section) {
    final total = totalOf(section);
    return total == 0 ? 0 : completedOf(section) / total;
  }

  /// Forgets the stories, after all the app's data was deleted.
  void clear() {
    _finishedStories = 0;
    notifyListeners();
  }
}
