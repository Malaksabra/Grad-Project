import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/stories/question_stories/logic/story_progress_tracker.dart';
import 'package:grad_project/features/stories/question_stories/models/question_story_models.dart';
import 'package:grad_project/features/stories/question_stories/screens/coming_soon_screen.dart';
import 'package:grad_project/features/stories/question_stories/screens/my_story_screen.dart';
import 'package:grad_project/features/stories/question_stories/screens/question_story_screen.dart';
import 'package:grad_project/features/stories/question_stories/screens/story_done_screen.dart';
import 'package:grad_project/features/stories/stories_texts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'question_story_test_data.dart';

// Requirement 15.1: the layout adapts to the phone's text size, up to 130%,
// without cutting off any text. Any overflow fails the test on its own.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // A small phone, where space runs out first.
  Future<void> pumpAtLargeText(
    WidgetTester tester,
    Widget screen, {
    Size size = const Size(360, 640),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pumpAndSettle();
  }

  testWidgets('the story page fits', (tester) async {
    await pumpAtLargeText(
      tester,
      QuestionStoryScreen(
        story: sampleStory,
        myStoryTitle: sampleMyStoryTitle,
        tracker: StoryProgressTracker(
          storage: InMemoryStoryProgressStorage(),
          isParentPreview: () => false,
        ),
        audio: FakeAudioService(),
      ),
    );
    await tester.tap(find.text('right one'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  // The real "sharing" story: under a picture, a word like "زعلانين" used to
  // break letter by letter and spill out of its card.
  testWidgets('a word under a picture stays on one line', (tester) async {
    final json = File('assets/data/question_stories.json').readAsStringSync();
    final library = QuestionStoryLibrary.fromJson(
      jsonDecode(json) as Map<String, dynamic>,
    );
    final sharing = library.stories.firstWhere((s) => s.id == 'sharing');
    final page = sharing.pages.firstWhere(
      (p) => p.choices.any((c) => c.label == 'زعلانين'),
    );
    await pumpAtLargeText(
      tester,
      QuestionStoryScreen(
        story: sharing,
        myStoryTitle: sampleMyStoryTitle,
        startStep: sharing.pages.indexOf(page),
        tracker: StoryProgressTracker(
          storage: InMemoryStoryProgressStorage(),
          isParentPreview: () => false,
        ),
        audio: FakeAudioService(),
      ),
    );

    for (final choice in page.choices) {
      final text = tester.renderObject<RenderParagraph>(
        find.text(choice.label),
      );
      expect(text.didExceedMaxLines, isFalse, reason: choice.label);
      expect(
        text.size.height,
        lessThan(text.text.style!.fontSize! * 1.3 * 2),
        reason: '${choice.label} must not wrap',
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('"my story" fits', (tester) async {
    await pumpAtLargeText(
      tester,
      MyStoryScreen(
        title: sampleMyStoryTitle,
        lines: const [
          (
            text: 'I saw my friend and we played together.',
            audio: null,
            image: 'assets/missing.png',
          ),
          (text: 'Second line.', audio: null, image: 'assets/missing.png'),
        ],
        audio: FakeAudioService(),
      ),
      // The book is watched sideways.
      size: const Size(640, 360),
    );
    // Waiting for it to settle let the book turn every page by itself:
    // all of them fit.
    expect(tester.takeException(), isNull);
  });

  testWidgets('"story done" fits', (tester) async {
    await pumpAtLargeText(
      tester,
      StoryDoneScreen(
        myStoryTitle: sampleMyStoryTitle,
        lines: const [(text: 'Line.', audio: null, image: 'a.png')],
        onStartAgain: (_) {},
      ),
    );

    expect(find.text(StoriesTexts.watchMyStory), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('"coming soon" fits', (tester) async {
    await pumpAtLargeText(
      tester,
      const ComingSoonScreen(title: 'A long story title for the card'),
    );

    expect(tester.takeException(), isNull);
  });
}
