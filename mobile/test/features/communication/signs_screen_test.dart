import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/core/feedback/reaction_overlay.dart';
import 'package:grad_project/core/theme/app_fonts.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/features/communication/communication_texts.dart';
import 'package:grad_project/features/communication/data/sign_progress_storage.dart';
import 'package:grad_project/features/communication/logic/sign_progress_tracker.dart';
import 'package:grad_project/features/communication/models/sign_progress.dart';
import 'package:grad_project/features/communication/screens/signs_screen.dart';
import 'package:grad_project/features/communication/services/speech_service.dart';
import 'package:grad_project/features/communication/signs_data.dart';
import 'package:grad_project/features/communication/widgets/action_buttons.dart';
import 'package:grad_project/features/communication/widgets/sign_character.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeSpeech implements SpeechService {
  final List<String> spoken = [];

  @override
  Future<void> speak(String text) async => spoken.add(text);

  @override
  Future<void> stop() async {}
}

void main() {
  late FakeSpeech speech;
  late SharedPreferencesSignProgressStorage storage;
  late SignProgressTracker tracker;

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
    storage = SharedPreferencesSignProgressStorage();
    tracker = SignProgressTracker(
      storage: storage,
      isParentPreview: () => false,
    );
  });

  // The characters never stop moving, so pumpAndSettle cannot be used.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> openSigns(WidgetTester tester, {double textScale = 1}) async {
    // Tall enough to build the whole page at once.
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
        home: SignsScreen(speechService: speech, tracker: tracker),
      ),
    );
    await settle(tester);
  }

  Future<void> closeSigns(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await settle(tester);
  }

  final waving = signSituations.first;

  Future<void> openWavingReply(
    WidgetTester tester, {
    double textScale = 1,
  }) async {
    await tracker.reach(waving.id, SignStep.reply);
    await openSigns(tester, textScale: textScale);
  }

  test('every wrong reply has an outcome, and the right one has none', () {
    for (final situation in signSituations) {
      for (final (index, option) in situation.replyOptions.indexed) {
        expect(
          option.outcome,
          index == situation.correctReply ? isNull : isNotEmpty,
          reason: option.label,
        );
      }
    }
    expect(signSituations.map((s) => s.id).toSet(), hasLength(4));
  });

  testWidgets('a wrong reply shows its outcome, then fades', (tester) async {
    await openWavingReply(tester);
    final wrong = waving.replyOptions[1];
    await tapText(tester, wrong.label);

    expect(find.text(wrong.outcome!), findsOneWidget);
    expect(
      tester
          .widgetList<SignCharacter>(find.byType(SignCharacter))
          .map((character) => character.pose),
      contains(SignPose.sad),
    );
    await tester.tap(find.byType(SoundButton));
    expect(speech.spoken.last, wrong.outcome);

    await tapText(tester, CommunicationTexts.tryAgainTogether);
    expect(find.text(CommunicationTexts.replyQuestion.boy), findsOneWidget);

    // The faded card does nothing any more.
    await tapText(tester, wrong.label);
    expect(find.text(wrong.outcome!), findsNothing);

    await tapText(tester, waving.reply.label);
    await tapText(tester, CommunicationTexts.seeResult);
    expect(find.text(waving.successText), findsOneWidget);
    final answers = await storage.readAnswers();
    expect(answers.single.question, SignStep.reply);
    expect(answers.single.isFirstTry, isFalse);
  });

  testWidgets('a wrong meaning only fades', (tester) async {
    await tracker.reach(waving.id, SignStep.meaning);
    await openSigns(tester);
    await tapText(tester, waving.meaningOptions[1].label);

    expect(find.text(CommunicationTexts.tryAgainTogether), findsNothing);
    // Only the shared bubble says "try again", with no second text (4.3).
    expect(find.text(CommunicationTexts.tryAgain.boy), findsNothing);
    expect(find.text(ReactionTexts.tryAgain), findsOneWidget);
  });

  testWidgets('the right answer closes all the cards', (tester) async {
    await tracker.reach(waving.id, SignStep.meaning);
    await openSigns(tester);

    InkWell cardOf(SignOption option) => tester.widget<InkWell>(
      find.ancestor(
        of: find.text(option.label),
        matching: find.byType(InkWell),
      ),
    );
    double opacityOf(SignOption option) => tester
        .widget<Opacity>(
          find
              .ancestor(
                of: find.text(option.label),
                matching: find.byType(Opacity),
              )
              .first,
        )
        .opacity;

    for (final option in waving.meaningOptions) {
      expect(cardOf(option).onTap, isNotNull);
    }
    await tapText(tester, waving.meaning.label);

    for (final option in waving.meaningOptions) {
      expect(cardOf(option).onTap, isNull);
      expect(opacityOf(option), option == waving.meaning ? 1 : lessThan(1));
    }
    expect(find.text(CommunicationTexts.goReply), findsOneWidget);
  });

  group('the shared reactions', () {
    final balloons = find.byKey(const ValueKey('reaction_balloons'));
    final tryAgain = find.text(ReactionTexts.tryAgain);

    testWidgets('a wrong meaning shows "try again", a right one balloons', (
      tester,
    ) async {
      await tracker.reach(waving.id, SignStep.meaning);
      await openSigns(tester);

      await tapText(tester, waving.meaningOptions[1].label);
      expect(tryAgain, findsOneWidget);
      expect(balloons, findsNothing);

      // It does not stop the child from choosing again at once.
      await tapText(tester, waving.meaning.label);
      expect(balloons, findsOneWidget);
      expect(tryAgain, findsNothing);

      // Going on does not carry the balloons to the next question.
      await tapText(tester, CommunicationTexts.goReply);
      expect(balloons, findsNothing);
    });

    testWidgets('a wrong reply shows its outcome before "try again"', (
      tester,
    ) async {
      await openWavingReply(tester);

      await tapText(tester, waving.replyOptions[1].label);
      expect(find.text(waving.replyOptions[1].outcome!), findsOneWidget);
      expect(tryAgain, findsNothing);

      await tapText(tester, CommunicationTexts.tryAgainTogether);
      expect(tryAgain, findsOneWidget);

      await tapText(tester, waving.reply.label);
      expect(balloons, findsOneWidget);
    });

    testWidgets('finishing all the situations shows balloons', (tester) async {
      await tracker.reach(signSituations.last.id, SignStep.result);
      await openSigns(tester);

      await tapText(tester, CommunicationTexts.finish);

      expect(balloons, findsOneWidget);
    });
  });

  testWidgets('goes on from the same question, with its faded card', (
    tester,
  ) async {
    await openWavingReply(tester);
    final wrong = waving.replyOptions[1];
    await tapText(tester, wrong.label);
    await closeSigns(tester);

    await openSigns(tester);
    expect(find.text(CommunicationTexts.replyQuestion.boy), findsOneWidget);
    await tapText(tester, wrong.label);
    expect(find.text(wrong.outcome!), findsNothing);

    await tapText(tester, waving.reply.label);
    expect((await storage.readAnswers()).single.isFirstTry, isFalse);
  });

  testWidgets('an answered question is not asked again', (tester) async {
    await tracker.reach(waving.id, SignStep.meaning);
    await openSigns(tester);
    await tapText(tester, waving.meaning.label);
    await closeSigns(tester);

    await openSigns(tester);
    expect(find.text(CommunicationTexts.replyQuestion.boy), findsOneWidget);
    expect(await storage.readAnswers(), hasLength(1));
  });

  testWidgets('finishing starts from the first situation next time', (
    tester,
  ) async {
    await tracker.reach(signSituations.last.id, SignStep.result);
    await openSigns(tester);
    await tapText(tester, CommunicationTexts.finish);
    expect(find.text(CommunicationTexts.allDone), findsOneWidget);
    await closeSigns(tester);

    await openSigns(tester);
    expect(
      find.text(CommunicationTexts.situationOf(number: 1, total: 4)),
      findsOneWidget,
    );
  });

  testWidgets('the clip leads to the first question', (tester) async {
    await openSigns(tester);
    for (var second = 0; second < 11; second++) {
      await tester.pump(const Duration(seconds: 1));
    }

    expect(find.text(waving.meaning.label), findsOneWidget);
    expect((await tracker.readToday())?.step, SignStep.meaning);
  });

  testWidgets('the outcome fits a small phone at 130% text size', (
    tester,
  ) async {
    await openWavingReply(tester, textScale: 1.3);
    await tapText(tester, waving.replyOptions[1].label);

    expect(tester.takeException(), isNull);
  });
}
