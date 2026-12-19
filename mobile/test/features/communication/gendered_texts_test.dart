import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/core/theme/app_fonts.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/features/child_profile/current_child.dart';
import 'package:grad_project/features/child_profile/models/child_profile.dart';
import 'package:grad_project/features/communication/communication_data.dart';
import 'package:grad_project/features/communication/communication_texts.dart';
import 'package:grad_project/features/communication/logic/sign_progress_tracker.dart';
import 'package:grad_project/features/communication/models/sign_progress.dart';
import 'package:grad_project/features/communication/screens/pain_screens.dart';
import 'package:grad_project/features/communication/screens/signs_screen.dart';
import 'package:grad_project/features/communication/screens/what_i_want_screen.dart';
import 'package:grad_project/features/communication/services/speech_service.dart';
import 'package:grad_project/features/communication/signs_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeSpeech implements SpeechService {
  final List<String> spoken = [];

  @override
  Future<void> speak(String text) async => spoken.add(text);

  @override
  Future<void> stop() async {}
}

// Requirement 3.2: the wording matches the child's gender.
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

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    speech = FakeSpeech();
  });
  tearDown(() => CurrentChild.instance.value = null);

  void setGender(ChildGender gender) =>
      CurrentChild.instance.value = ChildProfile(gender: gender);

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (_, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: screen,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  test('the sentence follows the gender, also after it changes', () {
    final food = needCategories.first;
    String sentence() => food.sentenceFor(food.items.first, isPolite: true);

    expect(sentence(), 'أنا عايز تفاح لو سمحت');
    setGender(ChildGender.girl);
    expect(sentence(), 'أنا عايزة تفاح لو سمحت');
    setGender(ChildGender.boy);
    expect(sentence(), 'أنا عايز تفاح لو سمحت');
  });

  for (final gender in ChildGender.values) {
    testWidgets('"what I want" speaks to a ${gender.name}', (tester) async {
      setGender(gender);
      await pump(tester, WhatIWantScreen(speechService: speech));

      expect(
        find.text(CommunicationTexts.teddyNeeds.of(gender)),
        findsOneWidget,
      );
      await tester.tap(find.text('موز'));
      await tester.pump();
      await tester.tap(find.text(CommunicationTexts.sayIt.of(gender)));
      await tester.pumpAndSettle();

      final sentence = '${CommunicationTexts.iWant.of(gender)} موز';
      expect(find.text(sentence), findsOneWidget);
      expect(speech.spoken.single, startsWith(sentence));
    });
  }

  testWidgets('the pain page speaks to a girl', (tester) async {
    setGender(ChildGender.girl);
    await pump(tester, Scaffold(body: PainBodyMap(speechService: speech)));

    expect(find.text('دوسي على المكان اللي بيوجعك'), findsOneWidget);
  });

  testWidgets('the signs speak to a girl', (tester) async {
    setGender(ChildGender.girl);
    final tracker = SignProgressTracker(isParentPreview: () => false);
    await tracker.reach(signSituations.first.id, SignStep.reply);
    await pump(tester, SignsScreen(speechService: speech, tracker: tracker));

    expect(find.text('هتردي بإيه؟'), findsOneWidget);
    await tester.tap(find.text('أبص بعيد'));
    await tester.pump();
    expect(find.text('صاحبك افتكر إنك مش شايفاه، وزعل شوية.'), findsOneWidget);
  });

  testWidgets("the girl's words fit a small phone at 130% text size", (
    tester,
  ) async {
    setGender(ChildGender.girl);
    await pump(tester, WhatIWantScreen(speechService: speech), textScale: 1.3);
    await tester.tap(find.text('موز'));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
