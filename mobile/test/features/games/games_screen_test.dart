import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/games/data/games_plan_storage.dart';
import 'package:grad_project/features/games/games_texts.dart';
import 'package:grad_project/features/games/models/game_kind.dart';
import 'package:grad_project/features/games/screens/games_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 2026-11-07 is a Saturday.
final DateTime _today = DateTime(2026, 11, 7, 10);

Widget _screen(InMemoryGamesPlanStorage storage) => MaterialApp(
  home: GamesScreen(onBack: () {}, storage: storage, now: () => _today),
);

// The card of a game in the "try the games" list, which is the last place
// the game's name shows on the page.
Future<void> _openGame(WidgetTester tester, String title) async {
  final card = find.text(title).last;
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('shows the section header and the memory cards game', (
    tester,
  ) async {
    await tester.pumpWidget(_screen(InMemoryGamesPlanStorage()));
    await tester.pumpAndSettle();

    expect(find.text(GamesTexts.sectionTitle), findsOneWidget);
    expect(find.text(GamesTexts.sectionSubtitle), findsOneWidget);
    expect(find.text(GamesTexts.memoryCardsTitle), findsWidgets);
  });

  testWidgets('opens the levels page, then a level to play', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_screen(InMemoryGamesPlanStorage()));
    await tester.pumpAndSettle();

    await _openGame(tester, GamesTexts.memoryCardsTitle);
    expect(find.text(GamesTexts.levelsTitle), findsOneWidget);

    await tester.tap(find.text(GamesTexts.levelTitle(0)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    // The practice comes first, then the game.
    await tester.tap(find.text(GamesTexts.practicePlay));
    await tester.pumpAndSettle();
    expect(find.text(GamesTexts.gameGuide), findsOneWidget);
  });

  testWidgets('the back button of a page returns to the one before', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_screen(InMemoryGamesPlanStorage()));
    await tester.pumpAndSettle();

    await _openGame(tester, GamesTexts.memoryCardsTitle);
    expect(find.text(GamesTexts.levelsTitle), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text(GamesTexts.levelsTitle), findsNothing);
    expect(find.text(GamesTexts.sectionSubtitle), findsOneWidget);
  });

  group('the parent plan', () {
    Future<InMemoryGamesPlanStorage> pumpPlan(WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final storage = InMemoryGamesPlanStorage();
      await tester.pumpWidget(_screen(storage));
      await tester.pumpAndSettle();
      return storage;
    }

    Future<void> openPart(WidgetTester tester, String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    testWidgets('shows this week\'s game and today\'s time', (tester) async {
      await pumpPlan(tester);

      expect(find.text(GamesTexts.weeklyGameLabel), findsOneWidget);
      expect(
        find.text(GamesTexts.todayTimeSummary('15:00', '15:00')),
        findsOneWidget,
      );
      final automatic = find.text(
        GamesTexts.nextWeekAutomatic(GamesTexts.puzzleTitle),
      );
      expect(automatic, findsNothing);
      await openPart(tester, GamesTexts.nextWeekGameLabel);
      expect(automatic, findsOneWidget);
    });

    testWidgets('opening a part closes the one before it', (tester) async {
      await pumpPlan(tester);

      await openPart(tester, GamesTexts.weeklyGameLabel);
      expect(find.text(GamesTexts.weeklyGameNote), findsOneWidget);
      await openPart(tester, GamesTexts.extraGameLabel);
      expect(find.text(GamesTexts.weeklyGameNote), findsNothing);
      expect(find.text(GamesTexts.extraGameNote), findsOneWidget);
    });

    testWidgets('changes the level of this week\'s game', (tester) async {
      final storage = await pumpPlan(tester);
      await openPart(tester, GamesTexts.weeklyGameLabel);

      await tester.tap(
        find.bySemanticsLabel(
          '${GamesTexts.memoryCardsTitle} ${GamesTexts.levelChipLabel(2)}',
        ),
      );
      await tester.pumpAndSettle();

      expect(storage.saved!.levelOf(GameKind.memory), 2);
    });

    testWidgets('adds the minutes the parent types, for today', (tester) async {
      final storage = await pumpPlan(tester);
      await openPart(tester, GamesTexts.todayTimeLabel);

      final field = find.byKey(const ValueKey('add_minutes_field'));
      // In the middle of the page, away from the top bar.
      await Scrollable.ensureVisible(tester.element(field), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.enterText(field, '5');
      await tester.tap(find.text(GamesTexts.addMinutes));
      await tester.pumpAndSettle();

      expect(storage.saved!.bonusSeconds, 300);
      expect(
        find.text(GamesTexts.todayTimeSummary('20:00', '20:00')),
        findsOneWidget,
      );
    });

    testWidgets('refuses more than 15 minutes in a day', (tester) async {
      final storage = await pumpPlan(tester);
      await openPart(tester, GamesTexts.todayTimeLabel);

      final field = find.byKey(const ValueKey('add_minutes_field'));
      // In the middle of the page, away from the top bar.
      await Scrollable.ensureVisible(tester.element(field), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.enterText(field, '16');
      await tester.tap(find.text(GamesTexts.addMinutes));
      await tester.pumpAndSettle();

      expect(find.text(GamesTexts.addMinutesError(15)), findsOneWidget);
      expect(storage.saved!.bonusSeconds, 0);

      await tester.enterText(field, '15');
      await tester.tap(find.text(GamesTexts.addMinutes));
      await tester.pumpAndSettle();

      expect(storage.saved!.bonusSeconds, 15 * 60);
      expect(find.text(GamesTexts.addMinutesNote(0)), findsOneWidget);
    });

    testWidgets('opens and closes an extra game', (tester) async {
      final storage = await pumpPlan(tester);
      await openPart(tester, GamesTexts.extraGameLabel);

      await tester.tap(find.bySemanticsLabel(GamesTexts.puzzleTitle).first);
      await tester.pumpAndSettle();
      expect(storage.saved!.extraGame, GameKind.puzzle);

      await tester.tap(find.text(GamesTexts.closeExtraGame));
      await tester.pumpAndSettle();
      expect(storage.saved!.extraGame, isNull);
    });

    testWidgets('chooses next week\'s game', (tester) async {
      final storage = await pumpPlan(tester);
      await openPart(tester, GamesTexts.nextWeekGameLabel);

      // The first is a choice of the open part, before the games list.
      await tester.tap(find.bySemanticsLabel(GamesTexts.oddOneOutTitle).first);
      await tester.pumpAndSettle();

      expect(storage.saved!.nextWeekGame, GameKind.oddOneOut);
    });
  });
}
