import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/stories/question_stories/logic/question_story_session.dart';
import 'package:grad_project/features/stories/question_stories/screens/my_story_screen.dart';
import 'package:grad_project/features/stories/stories_texts.dart';

import 'question_story_test_data.dart';

void main() {
  late FakeAudioService audio;

  setUp(() => audio = FakeAudioService());

  const List<ToldLine> lines = [
    (text: 'First line.', audio: 'assets/audio/one.mp3', image: 'a.png'),
    (text: 'Second line.', audio: null, image: 'b.png'),
  ];

  Future<void> openBook(
    WidgetTester tester, {
    bool reduceMotion = false,
  }) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        // Above the navigator, so the pushed book sees it too.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: reduceMotion),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => MyStoryScreen(
                      title: 'My story',
                      lines: lines,
                      audio: audio,
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    // Lets the book open and its first page start.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  bool bookIsOpen() => find.byType(MyStoryScreen).evaluate().isNotEmpty;

  // Moves time on in small steps, so page turns can run.
  Future<void> wait(WidgetTester tester, Duration time) async {
    const step = Duration(milliseconds: 100);
    for (var t = Duration.zero; t < time; t += step) {
      await tester.pump(step);
    }
  }

  testWidgets('turns the phone sideways, and back when it closes', (
    tester,
  ) async {
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await openBook(tester);
    final turned = calls.firstWhere(
      (call) => call.method == 'SystemChrome.setPreferredOrientations',
    );
    expect(turned.arguments, [
      'DeviceOrientation.landscapeLeft',
      'DeviceOrientation.landscapeRight',
    ]);

    calls.clear();
    await tester.tap(find.byTooltip(StoriesTexts.back));
    await tester.pumpAndSettle();
    final back = calls.firstWhere(
      (call) => call.method == 'SystemChrome.setPreferredOrientations',
    );
    expect(back.arguments, isEmpty);
  });

  testWidgets('opens on the first page and reads it aloud', (tester) async {
    await openBook(tester);

    expect(find.text('My story'), findsOneWidget);
    expect(find.text('First line.'), findsOneWidget);
    expect(audio.played, ['assets/audio/one.mp3']);
  });

  testWidgets('turns the page by itself when the voice ends', (tester) async {
    await openBook(tester);

    await wait(tester, const Duration(seconds: 2));

    expect(find.text('Second line.'), findsOneWidget);
  });

  testWidgets('a page with no voice yet stays its full time', (tester) async {
    await openBook(tester);
    await wait(tester, const Duration(seconds: 2));
    expect(find.text('Second line.'), findsOneWidget);

    await wait(tester, const Duration(seconds: 3));
    expect(find.text('Second line.'), findsOneWidget);

    // After the last page the book closes by itself.
    await wait(tester, const Duration(seconds: 3));
    expect(bookIsOpen(), isFalse);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('a voice that cannot play waits like a page with no voice', (
    tester,
  ) async {
    audio.canPlay = false;
    await openBook(tester);

    await wait(tester, const Duration(seconds: 2));
    expect(find.text('First line.'), findsOneWidget);

    await wait(tester, const Duration(seconds: 4));
    expect(find.text('Second line.'), findsOneWidget);
  });

  testWidgets('pausing stops the pages from turning', (tester) async {
    await openBook(tester);

    await tester.tap(find.byTooltip(StoriesTexts.pause));
    await wait(tester, const Duration(seconds: 8));

    expect(find.text('First line.'), findsOneWidget);
    expect(find.byTooltip(StoriesTexts.play), findsOneWidget);

    await tester.tap(find.byTooltip(StoriesTexts.play));
    await wait(tester, const Duration(seconds: 2));
    expect(find.text('Second line.'), findsOneWidget);
  });

  testWidgets('the child can turn pages by hand', (tester) async {
    await openBook(tester);
    await tester.tap(find.byTooltip(StoriesTexts.pause));

    await tester.tap(find.byTooltip(StoriesTexts.next));
    await tester.pumpAndSettle();
    expect(find.text('Second line.'), findsOneWidget);

    await tester.tap(find.byTooltip(StoriesTexts.previous));
    await tester.pumpAndSettle();
    expect(find.text('First line.'), findsOneWidget);
  });

  testWidgets('"next" on the last page closes the book', (tester) async {
    await openBook(tester);
    await tester.tap(find.byTooltip(StoriesTexts.pause));

    await tester.tap(find.byTooltip(StoriesTexts.next));
    await tester.pumpAndSettle();
    expect(find.text('Second line.'), findsOneWidget);

    await tester.tap(find.byTooltip(StoriesTexts.next));
    await tester.pumpAndSettle();
    expect(bookIsOpen(), isFalse);
  });

  testWidgets('the close button closes the book', (tester) async {
    await openBook(tester);

    await tester.tap(find.byTooltip(StoriesTexts.back));
    await tester.pumpAndSettle();

    expect(bookIsOpen(), isFalse);
  });

  testWidgets('with reduced motion the picture stays still (15.4)', (
    tester,
  ) async {
    await openBook(tester, reduceMotion: true);
    await wait(tester, const Duration(seconds: 1));

    final zoom = tester.widget<Transform>(
      find
          .ancestor(
            of: find.byType(Image).first,
            matching: find.byType(Transform),
          )
          .first,
    );
    expect(zoom.transform, Matrix4.identity());
  });

  testWidgets('the controls are big enough for a child (15.2)', (tester) async {
    await openBook(tester);

    for (final tooltip in [
      StoriesTexts.previous,
      StoriesTexts.pause,
      StoriesTexts.next,
    ]) {
      final size = tester.getSize(find.byTooltip(tooltip));
      expect(size.width, greaterThanOrEqualTo(64), reason: tooltip);
      expect(size.height, greaterThanOrEqualTo(64), reason: tooltip);
    }
  });

  testWidgets('the voice stops when the book closes', (tester) async {
    await openBook(tester);

    await tester.tap(find.byTooltip(StoriesTexts.back));
    await tester.pumpAndSettle();

    expect(audio.disposes, 1);
  });
}
