import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/core/feedback/reaction_overlay.dart';

void main() {
  Future<ReactionFeedback> pumpOverlay(
    WidgetTester tester, {
    bool reduceMotion = false,
  }) async {
    final feedback = ReactionFeedback();
    addTearDown(feedback.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduceMotion),
          child: Scaffold(body: ReactionOverlay(feedback: feedback)),
        ),
      ),
    );
    return feedback;
  }

  testWidgets('a good answer sends balloons up', (tester) async {
    final feedback = await pumpOverlay(tester);
    feedback.good();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byKey(const ValueKey('reaction_balloons')), findsOneWidget);
  });

  testWidgets('a wrong answer shows the "try again" bubble, then it goes', (
    tester,
  ) async {
    final feedback = await pumpOverlay(tester);
    feedback.tryAgain();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(ReactionTexts.tryAgain), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text(ReactionTexts.tryAgain), findsNothing);
  });

  testWidgets('with reduced motion nothing flies or wobbles (15.4)', (
    tester,
  ) async {
    final feedback = await pumpOverlay(tester, reduceMotion: true);
    feedback.good();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byKey(const ValueKey('reaction_balloons')), findsNothing);
    expect(find.text(ReactionTexts.good), findsOneWidget);
    for (final rotate in tester.widgetList<Transform>(
      find.descendant(
        of: find.byKey(const ValueKey('reaction_good')),
        matching: find.byType(Transform),
      ),
    )) {
      expect(rotate.transform, Matrix4.identity());
    }
  });

  testWidgets('the reaction never takes the child\'s taps', (tester) async {
    var taps = 0;
    final feedback = ReactionFeedback();
    addTearDown(feedback.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Stack(
          children: [
            Center(
              child: ElevatedButton(
                onPressed: () => taps++,
                child: const Text('tap'),
              ),
            ),
            Positioned.fill(child: ReactionOverlay(feedback: feedback)),
          ],
        ),
      ),
    );
    feedback.tryAgain();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('tap'), warnIfMissed: false);

    expect(taps, 1);
  });
}
