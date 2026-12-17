import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/core/feedback/reaction_overlay.dart';
import 'package:grad_project/features/stories/question_stories/logic/story_progress_tracker.dart';
import 'package:grad_project/features/stories/question_stories/screens/story_done_screen.dart';
import 'package:grad_project/features/stories/question_stories/screens/question_story_screen.dart';
import 'package:grad_project/features/stories/stories_texts.dart';
import 'package:grad_project/features/stories/widgets/read_aloud_button.dart';
import 'package:grad_project/features/stories/widgets/story_subtitle.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'question_story_test_data.dart';

void main() {
  late InMemoryStoryProgressStorage storage;
  late FakeAudioService audio;

  // Finishing a story saves a star on the phone.
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    storage = InMemoryStoryProgressStorage();
    audio = FakeAudioService();
  });

  // A tall screen, so every button is on screen without scrolling.
  void useTallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> openStory(WidgetTester tester, {int startStep = 0}) async {
    useTallScreen(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: QuestionStoryScreen(
          story: sampleStory,
          myStoryTitle: sampleMyStoryTitle,
          startStep: startStep,
          tracker: StoryProgressTracker(
            storage: storage,
            isParentPreview: () => false,
          ),
          audio: audio,
        ),
      ),
    );
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> finishStory(WidgetTester tester) async {
    await tapText(tester, 'right one');
    await tapText(tester, StoriesTexts.next);
    await tapText(tester, 'second right');
    await tapText(tester, StoriesTexts.next);
    await tapText(tester, 'practice right');
    await tapText(tester, StoriesTexts.finish);
  }

  List<String> toldInBook(WidgetTester tester) => [
    for (final line
        in tester.widget<StoryDoneScreen>(find.byType(StoryDoneScreen)).lines)
      line.text,
  ];

  testWidgets('shows the first question', (tester) async {
    await openStory(tester);

    expect(find.text('Where is my friend?'), findsOneWidget);
  });

  testWidgets('a wrong answer asks to try again once, in the middle', (
    tester,
  ) async {
    await openStory(tester);

    await tester.tap(find.text('wrong one'));
    await tester.pump(const Duration(milliseconds: 300));

    // Only the bubble says it: no second "try again" under the choices.
    expect(find.text(ReactionTexts.tryAgain), findsOneWidget);
    expect(
      find.textContaining('\u0646\u062C\u0631\u0651\u0628'),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
    expect(find.text('I saw my friend.'), findsNothing);
  });

  testWidgets('after the correct answer the story goes on as a subtitle', (
    tester,
  ) async {
    await openStory(tester);

    await tapText(tester, 'right one');

    expect(
      find.descendant(
        of: find.byType(StorySubtitle),
        matching: find.text('I saw my friend.'),
      ),
      findsOneWidget,
    );
    // All the choices stay; only the correct one has the check mark.
    expect(find.text('right one'), findsOneWidget);
    expect(find.text('wrong one'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
  });

  testWidgets('answers get the same balloons and bubble as the games', (
    tester,
  ) async {
    await openStory(tester);

    await tester.tap(find.text('wrong one'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(ReactionTexts.tryAgain), findsOneWidget);
    await tester.pumpAndSettle();

    await tester.tap(find.text('right one'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('reaction_balloons')), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('a correct answer shows the sentence and a check mark', (
    tester,
  ) async {
    await openStory(tester);

    await tapText(tester, 'right one');

    expect(find.text('I saw my friend.'), findsOneWidget);
    // The color is not the only sign of a correct answer (15.3).
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
  });

  testWidgets('the next button moves to the next question', (tester) async {
    await openStory(tester);

    await tapText(tester, 'right one');
    await tapText(tester, StoriesTexts.next);

    expect(find.text('Second?'), findsOneWidget);
  });

  testWidgets('saves each answer: first try or after trying again', (
    tester,
  ) async {
    await openStory(tester);

    await tapText(tester, 'right one');
    await tapText(tester, StoriesTexts.next);
    await tapText(tester, 'second wrong');
    await tapText(tester, 'second right');

    expect(storage.answers.map((a) => a.isFirstTry), [true, false]);
    expect(storage.answers.map((a) => a.step), [0, 1]);
  });

  testWidgets('saves the page reached, to go on from it today', (tester) async {
    await openStory(tester);

    await tapText(tester, 'right one');
    await tapText(tester, StoriesTexts.next);

    expect(storage.progress['sample']?.step, 1);
  });

  testWidgets('opens on a saved page with the earlier sentences', (
    tester,
  ) async {
    await openStory(tester, startStep: 1);

    expect(find.text('Second?'), findsOneWidget);
    await tapText(tester, 'second right');
    await tapText(tester, StoriesTexts.next);
    await tapText(tester, 'practice right');
    await tapText(tester, StoriesTexts.finish);

    expect(toldInBook(tester), ['I saw my friend.', 'Second line.']);
  });

  testWidgets('finishing shows the whole story in the child words', (
    tester,
  ) async {
    await openStory(tester);

    await finishStory(tester);

    expect(
      tester.widget<StoryDoneScreen>(find.byType(StoryDoneScreen)).myStoryTitle,
      'My story',
    );
    expect(toldInBook(tester), ['I saw my friend.', 'Second line.']);
    // The "story done" page, upright, lets the child choose what's next.
    expect(find.text(StoriesTexts.theEnd), findsOneWidget);
    expect(find.text(StoriesTexts.watchMyStory), findsOneWidget);
    expect(storage.completed, {'sample'});
  });

  testWidgets('"start again" opens the story from the first page', (
    tester,
  ) async {
    await openStory(tester);
    await finishStory(tester);

    await tapText(tester, StoriesTexts.startAgain);

    expect(find.text('Where is my friend?'), findsOneWidget);
    expect(find.text('I saw my friend.'), findsNothing);
  });

  group('reading aloud', () {
    testWidgets('reads the question by itself when the page opens', (
      tester,
    ) async {
      await openStory(tester);
      await tester.pump();

      expect(audio.played, ['assets/audio/where.mp3']);
    });

    testWidgets('the button says the question again', (tester) async {
      await openStory(tester);
      await tester.pump();

      await tester.tap(find.byIcon(Icons.volume_up_rounded));
      await tester.pump();

      expect(audio.played, [
        'assets/audio/where.mp3',
        'assets/audio/where.mp3',
      ]);
    });

    testWidgets('a tapped choice says its name', (tester) async {
      await openStory(tester);
      await tester.pump();
      audio.played.clear();

      await tester.tap(find.text('wrong one'));
      await tester.pump();

      expect(audio.played, ['assets/audio/wrong.mp3']);
      await tester.pumpAndSettle();
    });

    testWidgets('a correct choice says its name, then the story goes on', (
      tester,
    ) async {
      await openStory(tester);
      await tester.pump();
      audio.played.clear();

      await tester.tap(find.text('right one'));
      await tester.pump();

      expect(audio.played, ['assets/audio/right.mp3', 'assets/audio/line.mp3']);
      await tester.pumpAndSettle();
    });

    testWidgets('a page with no question voice stays quiet', (tester) async {
      await openStory(tester, startStep: 1);
      await tester.pump();

      expect(audio.played, isEmpty);
    });

    testWidgets('with no voice yet, shows the text and a muted icon', (
      tester,
    ) async {
      await openStory(tester, startStep: 1);

      expect(find.text('Second?'), findsOneWidget);
      expect(find.byIcon(Icons.volume_off_rounded), findsOneWidget);
    });

    testWidgets('a voice that cannot play turns into the muted icon', (
      tester,
    ) async {
      audio.canPlay = false;
      await openStory(tester);

      await tester.tap(find.byIcon(Icons.volume_up_rounded));
      await tester.pump();

      expect(find.byIcon(Icons.volume_off_rounded), findsOneWidget);
    });

    testWidgets('the voice stops when the story closes', (tester) async {
      await openStory(tester);

      await tester.pumpWidget(const SizedBox());

      expect(audio.disposes, 1);
    });
  });

  testWidgets('buttons are big enough for a child (15.2)', (tester) async {
    await openStory(tester);

    final readAloud = tester.getSize(find.byType(ReadAloudButton));
    expect(readAloud.width, greaterThanOrEqualTo(64));
    expect(readAloud.height, greaterThanOrEqualTo(64));
    final close = tester.getSize(
      find.ancestor(
        of: find.byIcon(Icons.close),
        matching: find.byType(IconButton),
      ),
    );
    expect(close.width, greaterThanOrEqualTo(64));
    expect(close.height, greaterThanOrEqualTo(64));
  });
}
