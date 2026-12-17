import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/stories/question_stories/logic/story_progress_tracker.dart';
import 'package:grad_project/features/stories/question_stories/screens/coming_soon_screen.dart';
import 'package:grad_project/features/stories/question_stories/screens/my_story_screen.dart';
import 'package:grad_project/features/stories/question_stories/screens/question_story_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'question_story_test_data.dart';

// Requirement 15.1: the layout adapts to the phone's text size, up to 130%,
// without cutting off any text. Any overflow fails the test on its own.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // A small phone, where space runs out first.
  Future<void> pumpAtLargeText(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(360, 640);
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

  testWidgets('"my story" fits', (tester) async {
    await pumpAtLargeText(
      tester,
      MyStoryScreen(
        title: sampleMyStoryTitle,
        lines: const [
          (text: 'I saw my friend and we played together.', audio: null),
          (text: 'Second line.', audio: null),
        ],
        onStartAgain: (_) {},
        audio: FakeAudioService(),
      ),
    );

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
