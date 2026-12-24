import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/core/theme/app_fonts.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/features/communication/communication_texts.dart';
import 'package:grad_project/features/communication/screens/pain_call_screen.dart';
import 'package:grad_project/features/communication/screens/pain_screens.dart';
import 'package:grad_project/features/communication/services/mama_call.dart';
import 'package:grad_project/features/communication/services/speech_service.dart';
import 'package:grad_project/features/communication/widgets/action_buttons.dart';
import 'package:grad_project/features/communication/widgets/breathing_friend.dart';
import 'package:grad_project/features/communication/widgets/hold_to_close_button.dart';

class FakeSpeech implements SpeechService {
  final List<String> spoken = [];

  @override
  Future<void> speak(String text) async => spoken.add(text);

  @override
  Future<void> stop() async {}
}

void main() {
  late FakeSpeech speech;

  // The default test font is much wider than the app's fonts.
  setUpAll(() async {
    Future<void> loadFont(String family, String file) => (FontLoader(
      family,
    )..addFont(rootBundle.load('assets/fonts/$file'))).load();
    await loadFont(AppFonts.display, 'BalooBhaijaan2-Bold.ttf');
    await loadFont(AppFonts.body, 'ReadexPro-Regular.ttf');
  });

  setUp(() => speech = FakeSpeech());

  Future<void> pumpMap(
    WidgetTester tester, {
    double textScale = 1,
    bool isCalm = false,
  }) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    if (isCalm) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
    }
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (_, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: Scaffold(
          body: SingleChildScrollView(
            child: PainBodyMap(speechService: speech),
          ),
        ),
      ),
    );
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(finder);
  }

  Future<void> pick(WidgetTester tester, String area, String part) async {
    await tester.tap(find.bySemanticsLabel(area).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(part));
    await tapVisible(tester, find.text('كتير'));
    await tester.pumpAndSettle();
  }

  // The friend never stops breathing, so pumpAndSettle cannot be used here.
  Future<void> callMama(WidgetTester tester) async {
    await pick(tester, 'وشي', 'راسي');
    await tapVisible(tester, find.text(CommunicationTexts.tellMama));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> hold(WidgetTester tester, Duration duration) async {
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(HoldToCloseButton)),
    );
    // The press is recognized first; the next frame starts the filling.
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    await tester.pump(duration);
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('the sentence is read once the part and level are picked', (
    tester,
  ) async {
    await pumpMap(tester);
    await tester.tap(find.bySemanticsLabel('وشي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('راسي'));
    await tester.pumpAndSettle();
    expect(speech.spoken, isEmpty);

    await tapVisible(tester, find.text('كتير'));
    expect(speech.spoken, ['راسي بتوجعني كتير']);
  });

  testWidgets('the back and the arm take the masculine verb', (tester) async {
    await pumpMap(tester);
    await pick(tester, 'بطني', 'ضهري');
    expect(speech.spoken.last, 'ضهري بيوجعني كتير');

    await tester.pageBack();
    await tester.pumpAndSettle();
    await pick(tester, 'إيدي', 'دراعي');
    expect(speech.spoken.last, 'دراعي بيوجعني كتير');
  });

  testWidgets('mama is called again and again until she closes the page', (
    tester,
  ) async {
    await pumpMap(tester);
    await callMama(tester);
    final call = CommunicationTexts.callMama('راسي بتوجعني كتير');
    int calls() => speech.spoken.where((text) => text == call).length;

    expect(find.byType(BreathingFriend), findsOneWidget);
    expect(calls(), 1);
    await tester.pump(MamaCall.repeatEvery);
    expect(calls(), 2);
    await tester.pump(MamaCall.repeatEvery);
    expect(calls(), 3);

    // An animation ends on the first frame after its duration.
    await hold(
      tester,
      HoldToCloseButton.holdDuration + const Duration(milliseconds: 50),
    );
    expect(find.byType(PainCallScreen), findsNothing);
    expect(find.byType(PainBodyMap), findsOneWidget);
    await tester.pump(MamaCall.repeatEvery * 2);
    expect(calls(), 3);
  });

  for (final isCalm in [false, true]) {
    testWidgets('a tap or the back button does not close it '
        '(animations removed: $isCalm)', (tester) async {
      await pumpMap(tester, isCalm: isCalm);
      await callMama(tester);

      await hold(tester, const Duration(milliseconds: 500));
      expect(find.byType(PainCallScreen), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(PainCallScreen), findsOneWidget);
    });
  }

  testWidgets('the calming words are not cut off by the next call', (
    tester,
  ) async {
    await pumpMap(tester);
    await callMama(tester);
    await tester.pump(MamaCall.repeatEvery - const Duration(seconds: 3));
    await tester.ensureVisible(find.byType(SoundButton));
    await tester.pump();
    await tester.tap(find.byType(SoundButton));
    await tester.pump(const Duration(seconds: 5));

    expect(speech.spoken.last, CommunicationTexts.calmGuidance);
  });

  testWidgets('the words follow the breath', (tester) async {
    await pumpMap(tester);
    await callMama(tester);
    expect(find.text(CommunicationTexts.breatheIn), findsOneWidget);

    await tester.pump(BreathingFriend.halfBreath);
    expect(find.text(CommunicationTexts.breatheOut), findsOneWidget);
  });

  testWidgets('fits a small phone at 130% text size', (tester) async {
    await pumpMap(tester, textScale: 1.3);
    await callMama(tester);

    expect(tester.takeException(), isNull);
  });
}
