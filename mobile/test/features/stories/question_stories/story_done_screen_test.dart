import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/stories/question_stories/logic/question_story_session.dart';
import 'package:grad_project/features/stories/question_stories/screens/my_story_screen.dart';
import 'package:grad_project/features/stories/question_stories/screens/story_done_screen.dart';
import 'package:grad_project/features/stories/stories_texts.dart';

import 'question_story_test_data.dart';

void main() {
  late int startAgainTaps;

  setUp(() => startAgainTaps = 0);

  const List<ToldLine> lines = [
    (text: 'First line.', audio: null, image: 'a.png'),
  ];

  // Opens the page over a "stories list" page, so "finish" can go back.
  Future<void> openDone(
    WidgetTester tester, {
    List<ToldLine> told = lines,
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => StoryDoneScreen(
                      myStoryTitle: 'My story',
                      lines: told,
                      onStartAgain: (_) => startAgainTaps++,
                      audio: FakeAudioService(),
                      pageTime: const Duration(seconds: 1),
                    ),
                  ),
                ),
                child: const Text('stories'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('stories'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('praises the child with a star and balloons', (tester) async {
    await openDone(tester);

    expect(find.text(StoriesTexts.theEnd), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    expect(find.byKey(const ValueKey('reaction_balloons')), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('offers the three choices, the book with a turning phone', (
    tester,
  ) async {
    await openDone(tester);
    await tester.pumpAndSettle();

    expect(find.text(StoriesTexts.watchMyStory), findsOneWidget);
    expect(find.byIcon(Icons.screen_rotation_rounded), findsOneWidget);
    expect(find.text(StoriesTexts.startAgain), findsOneWidget);
    expect(find.text(StoriesTexts.finish), findsOneWidget);
  });

  testWidgets('the book opens, and comes back here when it ends', (
    tester,
  ) async {
    await openDone(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text(StoriesTexts.watchMyStory));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(MyStoryScreen), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(MyStoryScreen), findsNothing);
    expect(find.text(StoriesTexts.watchMyStory), findsOneWidget);
  });

  testWidgets('coming back from the book, even halfway, is calm', (
    tester,
  ) async {
    await openDone(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text(StoriesTexts.watchMyStory));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    // Closed in the middle of the book.
    await tester.tap(find.byTooltip(StoriesTexts.back));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(MyStoryScreen), findsNothing);
    expect(find.text(StoriesTexts.watchMyStory), findsOneWidget);
    // The balloons were for finishing the questions, once.
    expect(find.byKey(const ValueKey('reaction_balloons')), findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('"start again" and "finish" do what they say', (tester) async {
    await openDone(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text(StoriesTexts.startAgain));
    expect(startAgainTaps, 1);

    await tester.tap(find.text(StoriesTexts.finish));
    await tester.pumpAndSettle();
    expect(find.byType(StoryDoneScreen), findsNothing);
    expect(find.text('stories'), findsOneWidget);
  });

  testWidgets('with no told sentence there is no book to watch', (
    tester,
  ) async {
    await openDone(tester, told: const []);
    await tester.pumpAndSettle();

    expect(find.text(StoriesTexts.watchMyStory), findsNothing);
    expect(find.text(StoriesTexts.startAgain), findsOneWidget);
  });
}
