import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/core/theme/app_fonts.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/features/communication/communication_data.dart';
import 'package:grad_project/features/communication/communication_texts.dart';
import 'package:grad_project/features/communication/screens/need_result_screen.dart';
import 'package:grad_project/features/communication/screens/what_i_want_screen.dart';
import 'package:grad_project/features/communication/services/speech_service.dart';
import 'package:grad_project/features/communication/widgets/action_buttons.dart';

class FakeSpeech implements SpeechService {
  final List<String> spoken = [];
  int stopCount = 0;

  @override
  Future<void> speak(String text) async => spoken.add(text);

  @override
  Future<void> stop() async => stopCount++;
}

void main() {
  late FakeSpeech speech;

  // The default test font is much wider than the app's fonts, so the size
  // checks would fail for no reason.
  setUpAll(() async {
    Future<void> loadFont(String family, String file) => (FontLoader(
      family,
    )..addFont(rootBundle.load('assets/fonts/$file'))).load();
    await loadFont(AppFonts.display, 'BalooBhaijaan2-Bold.ttf');
    await loadFont(AppFonts.body, 'ReadexPro-Regular.ttf');
  });

  setUp(() => speech = FakeSpeech());

  Future<void> pumpScreen(WidgetTester tester, {double textScale = 1}) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: WhatIWantScreen(speechService: speech),
        ),
      ),
    );
  }

  final sayItButton = find.widgetWithText(
    PrimaryActionButton,
    CommunicationTexts.sayIt.boy,
  );

  // The page builds its rows only near the screen, so scroll to find them.
  Future<void> scrollTo(WidgetTester tester, Finder finder, double step) async {
    await tester.scrollUntilVisible(
      finder,
      step,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  Future<void> sayCard(WidgetTester tester, String label) async {
    await scrollTo(tester, find.text(label), 100);
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
    await scrollTo(tester, sayItButton, -100);
    await tester.tap(sayItButton);
    await tester.pumpAndSettle();
  }

  testWidgets('"say it" waits for a card', (tester) async {
    await pumpScreen(tester);

    expect(tester.widget<PrimaryActionButton>(sayItButton).onPressed, isNull);
  });

  testWidgets('"say it" shows the card, reads the sentence and praises', (
    tester,
  ) async {
    await pumpScreen(tester);
    await sayCard(tester, 'موز');

    expect(find.byType(NeedResultScreen), findsOneWidget);
    expect(find.text('🍌'), findsOneWidget);
    expect(find.text('أنا عايز موز'), findsOneWidget);
    expect(find.text(CommunicationTexts.sentencePraise), findsOneWidget);
    expect(speech.spoken, [
      CommunicationTexts.sentenceThenPraise('أنا عايز موز'),
    ]);
  });

  testWidgets('mama is never mentioned, also when asking for help', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.tap(find.text(CommunicationTexts.askForHelp));
    await tester.pumpAndSettle();
    expect(find.text(CommunicationTexts.tellMama), findsNothing);

    await sayCard(tester, needCategories[4].items.first.label);

    expect(find.byType(NeedResultScreen), findsOneWidget);
    expect(find.textContaining('ماما'), findsNothing);
  });

  testWidgets('the sentence can be heard again, without the praise', (
    tester,
  ) async {
    await pumpScreen(tester);
    await sayCard(tester, 'موز');
    await tester.tap(find.byType(SoundButton));

    expect(speech.spoken.last, 'أنا عايز موز');
  });

  testWidgets('"another thing" stops the voice and clears the card', (
    tester,
  ) async {
    await pumpScreen(tester);
    await sayCard(tester, 'موز');
    await tester.tap(find.text(CommunicationTexts.anotherThing));
    await tester.pumpAndSettle();

    expect(find.byType(NeedResultScreen), findsNothing);
    expect(speech.stopCount, 1);
    expect(find.text(CommunicationTexts.pickCard.boy), findsOneWidget);
  });

  testWidgets('fits a small phone at 130% text size', (tester) async {
    await pumpScreen(tester, textScale: 1.3);
    await sayCard(tester, 'موز');

    expect(tester.takeException(), isNull);
  });
}
