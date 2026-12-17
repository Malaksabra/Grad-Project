import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/stories/question_stories/logic/story_progress_tracker.dart';
import 'package:grad_project/features/stories/question_stories/models/story_progress.dart';

import 'question_story_test_data.dart';

void main() {
  late InMemoryStoryProgressStorage storage;
  late FakeStoryClock clock;
  late bool isPreview;

  setUp(() {
    storage = InMemoryStoryProgressStorage();
    clock = FakeStoryClock();
    isPreview = false;
  });

  StoryProgressTracker newTracker() => StoryProgressTracker(
    storage: storage,
    now: clock.now,
    isParentPreview: () => isPreview,
  );

  group('going on from the same page (4.2)', () {
    test('a new story starts on the first page', () async {
      expect(await newTracker().startStep('s', stepCount: 3), 0);
    });

    test('a story left today goes on from the same page', () async {
      final tracker = newTracker();
      await tracker.reachStep('s', 2);

      expect(await tracker.startStep('s', stepCount: 3), 2);
    });

    test('on a new day it starts again from the beginning', () async {
      final tracker = newTracker();
      await tracker.reachStep('s', 2);
      clock.time = clock.time.add(const Duration(days: 1));

      expect(await tracker.startStep('s', stepCount: 3), 0);
    });

    test('a finished story starts again from the beginning', () async {
      final tracker = newTracker();
      await tracker.reachStep('s', 2);
      await tracker.completeStory('s');

      expect(await tracker.startStep('s', stepCount: 3), 0);
    });

    test('a saved page past the end starts from the beginning', () async {
      final tracker = newTracker();
      await tracker.reachStep('s', 5);

      expect(await tracker.startStep('s', stepCount: 3), 0);
    });
  });

  group('answers (11.1)', () {
    test('saves the first try and the try again', () async {
      final tracker = newTracker();
      await tracker.recordAnswer('s', 0, isFirstTry: true);
      await tracker.recordAnswer('s', 1, isFirstTry: false);

      expect(storage.answers.map((a) => a.isFirstTry), [true, false]);
      expect(storage.answers.first.day, '2026-12-17');
      expect(storage.answers.last.step, 1);
    });
  });

  group('finished stories', () {
    test('are counted once each', () async {
      final tracker = newTracker();
      await tracker.completeStory('a');
      await tracker.completeStory('a');

      expect(await tracker.completedCount(['a', 'b']), 1);
    });

    test('only stories still in the list are counted', () async {
      storage.completed.add('old story');

      expect(await newTracker().completedCount(['a']), 0);
    });
  });

  group("parents' preview (1.4)", () {
    test('saves nothing', () async {
      isPreview = true;
      final tracker = newTracker();
      await tracker.reachStep('s', 2);
      await tracker.recordAnswer('s', 0, isFirstTry: true);
      await tracker.completeStory('s');

      expect(storage.progress, isEmpty);
      expect(storage.answers, isEmpty);
      expect(storage.completed, isEmpty);
    });

    test("does not open the child's saved page", () async {
      storage.progress['s'] = const StoryProgress(
        day: '2026-12-17',
        step: 1,
        isCompleted: false,
      );
      isPreview = true;

      expect(await newTracker().startStep('s', stepCount: 3), 0);
    });
  });
}
