import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/child_profile/current_child.dart';
import 'package:grad_project/features/child_profile/data/child_profile_storage.dart';
import 'package:grad_project/features/child_profile/models/child_profile.dart';
import 'package:grad_project/features/opening/opening_gate.dart';
import 'package:grad_project/features/opening/opening_painter.dart';

class _BrokenStorage extends InMemoryChildProfileStorage {
  @override
  Future<ChildProfile?> read() async => throw Exception('unreadable');
}

void main() {
  tearDown(() => CurrentChild.instance.value = null);

  var finishedCount = 0;
  setUp(() => finishedCount = 0);

  Future<void> open(
    WidgetTester tester, {
    ChildProfile? profile,
    ChildProfileStorage? storage,
    bool isCalm = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: isCalm),
          child: OpeningGate(
            storage: storage ?? InMemoryChildProfileStorage(profile),
            onFinished: () => finishedCount++,
            child: const Text('the app'),
          ),
        ),
      ),
    );
    // The saved answers arrive, then the scene starts.
    await tester.pump();
    await tester.pump();
  }

  final scene = find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is OpeningPainter,
  );
  OpeningPainter painter(WidgetTester tester) =>
      tester.widget<CustomPaint>(scene).painter! as OpeningPainter;

  testWidgets('the first launch shows only the steps', (tester) async {
    await open(tester);

    expect(painter(tester).gender, isNull);
    await tester.pumpAndSettle();
    expect(find.text('the app'), findsOneWidget);
    expect(scene, findsNothing);
  });

  for (final gender in ChildGender.values) {
    testWidgets('the saved ${gender.name} walks in it', (tester) async {
      await open(tester, profile: ChildProfile(gender: gender));

      expect(painter(tester).gender, gender);
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('the app'), findsNothing);
      await tester.pumpAndSettle();
      expect(find.text('the app'), findsOneWidget);
    });
  }

  testWidgets('a tap skips it', (tester) async {
    await open(tester, profile: const ChildProfile(gender: ChildGender.girl));
    await tester.pump(const Duration(seconds: 1));
    expect(finishedCount, 0);

    await tester.tap(scene);
    await tester.pump();
    expect(find.text('the app'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(scene, findsNothing);
    expect(finishedCount, 1);
  });

  testWidgets('with reduced motion a still picture is shown', (tester) async {
    await open(
      tester,
      profile: const ChildProfile(gender: ChildGender.boy),
      isCalm: true,
    );
    final first = painter(tester).seconds.value;

    await tester.pump(const Duration(seconds: 1));
    expect(painter(tester).seconds.value, first);
    await tester.pumpAndSettle();
    expect(find.text('the app'), findsOneWidget);
  });

  testWidgets('unreadable answers do not stop the app', (tester) async {
    await open(tester, storage: _BrokenStorage());

    await tester.pumpAndSettle();
    expect(find.text('the app'), findsOneWidget);
  });
}
