import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/games/data/games_plan_storage.dart';
import 'package:grad_project/features/games/games_texts.dart';
import 'package:grad_project/features/games/logic/games_settings.dart';
import 'package:grad_project/features/games/models/game_kind.dart';
import 'package:grad_project/features/games/models/games_plan.dart';
import 'package:grad_project/features/games/screens/child_game_screen.dart';
import 'package:grad_project/features/games/screens/game_launcher.dart';
import 'package:grad_project/features/games/screens/memory_game_screen.dart';
import 'package:grad_project/features/games/screens/odd_one_out_game_screen.dart';
import 'package:grad_project/features/games/screens/puzzle_game_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 2026-11-07 is a Saturday.
final DateTime _today = DateTime(2026, 11, 7, 10);
final DateTime _tomorrow = DateTime(2026, 11, 8, 9);

GamesPlan _plan({
  GameKind weekly = GameKind.memory,
  GameKind? extra,
  Map<GameKind, int> levels = const {},
  int usedSeconds = 0,
}) => GamesPlan(
  weekKey: '2026-11-07',
  weeklyGame: weekly,
  extraGame: extra,
  levels: levels,
  dayKey: '2026-11-07',
  usedSeconds: usedSeconds,
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pumpChild(
    WidgetTester tester,
    GamesPlanStorage storage, {
    DateTime? now,
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: ChildGameScreen(storage: storage, now: () => now ?? _today),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows only the weekly game, at the level the parent set', (
    tester,
  ) async {
    await pumpChild(
      tester,
      InMemoryGamesPlanStorage(
        _plan(weekly: GameKind.puzzle, levels: {GameKind.puzzle: 1}),
      ),
    );

    expect(find.text(GamesTexts.puzzleTitle), findsOneWidget);
    expect(find.text(GamesTexts.levelTitle(1)), findsOneWidget);
    expect(find.text(GamesTexts.memoryCardsTitle), findsNothing);
    expect(find.text(GamesTexts.oddOneOutTitle), findsNothing);
  });

  testWidgets('opens the game at the level the parent set', (tester) async {
    await pumpChild(
      tester,
      InMemoryGamesPlanStorage(
        _plan(weekly: GameKind.puzzle, levels: {GameKind.puzzle: 1}),
      ),
    );

    await tester.tap(find.text(GamesTexts.puzzleTitle));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text(GamesTexts.practicePlay));
    await tester.pump();

    final game = tester.widget<PuzzleGameScreen>(find.byType(PuzzleGameScreen));
    expect(game.levelIndex, 1);
  });

  testWidgets('shows the extra game the parent opened', (tester) async {
    await pumpChild(
      tester,
      InMemoryGamesPlanStorage(_plan(extra: GameKind.oddOneOut)),
    );

    expect(find.text(GamesTexts.memoryCardsTitle), findsOneWidget);
    expect(find.text(GamesTexts.oddOneOutTitle), findsOneWidget);
  });

  testWidgets('shows the time left and no parent controls', (tester) async {
    await pumpChild(tester, InMemoryGamesPlanStorage(_plan(usedSeconds: 60)));

    expect(find.text(GamesTexts.timeLeftLabel), findsOneWidget);
    expect(find.text('14:00'), findsOneWidget);
    expect(find.text(GamesTexts.chooseForChild), findsNothing);
    expect(find.text(GamesTexts.planTitle), findsNothing);
  });

  testWidgets('when today\'s time is over it shows the done message', (
    tester,
  ) async {
    await pumpChild(
      tester,
      InMemoryGamesPlanStorage(
        _plan(usedSeconds: GamesSettings.defaultDailySeconds),
      ),
    );

    expect(find.text(GamesTexts.childDoneTitle), findsOneWidget);
    expect(find.text(GamesTexts.memoryCardsTitle), findsNothing);
  });

  testWidgets('the next day the games open again', (tester) async {
    await pumpChild(
      tester,
      InMemoryGamesPlanStorage(
        _plan(usedSeconds: GamesSettings.defaultDailySeconds),
      ),
      now: _tomorrow,
    );

    expect(find.text(GamesTexts.childDoneTitle), findsNothing);
    expect(find.text(GamesTexts.memoryCardsTitle), findsOneWidget);
  });

  testWidgets('playing uses today\'s time, and the game closes at once', (
    tester,
  ) async {
    final storage = InMemoryGamesPlanStorage(
      _plan(usedSeconds: GamesSettings.defaultDailySeconds - 3),
    );
    await pumpChild(tester, storage);

    await tester.tap(find.text(GamesTexts.memoryCardsTitle));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text(GamesTexts.practicePlay));
    await tester.pump();
    expect(find.byType(MemoryGameScreen), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));

    expect(find.byType(MemoryGameScreen), findsNothing);
    expect(find.text(GamesTexts.childDoneTitle), findsOneWidget);
    expect(storage.saved!.usedSeconds, GamesSettings.defaultDailySeconds);
  });

  testWidgets('no play time is counted while the app is in the background', (
    tester,
  ) async {
    final storage = InMemoryGamesPlanStorage(_plan());
    await pumpChild(tester, storage);

    await tester.tap(find.text(GamesTexts.memoryCardsTitle));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text(GamesTexts.practicePlay));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    final before = storage.saved!.usedSeconds;

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 30));
    expect(storage.saved!.usedSeconds, before);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 2));
    expect(storage.saved!.usedSeconds, before + 2);
  });

  testWidgets('the child can play again after the level time is up', (
    tester,
  ) async {
    await pumpChild(tester, InMemoryGamesPlanStorage(_plan()));

    await tester.tap(find.text(GamesTexts.memoryCardsTitle));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text(GamesTexts.practicePlay));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('card_0')));
    await tester.pump(const Duration(seconds: 125));

    expect(find.text(GamesTexts.timeUp), findsOneWidget);
    expect(find.text(GamesTexts.tryAgain), findsOneWidget);
  });

  group('buildGameScreen', () {
    testWidgets('gives the right page for every game', (tester) async {
      expect(buildGameScreen(GameKind.memory, 0), isA<MemoryGameScreen>());
      expect(buildGameScreen(GameKind.puzzle, 0), isA<PuzzleGameScreen>());
      expect(
        buildGameScreen(GameKind.oddOneOut, 0),
        isA<OddOneOutGameScreen>(),
      );
    });

    testWidgets('a game reports the end of a round only once', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var reports = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: MemoryGameScreen(
            levelIndex: 0,
            random: Random(1),
            onFinished: (_) => reports++,
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('card_0')));
      await tester.pump(const Duration(seconds: 125));
      await tester.pump(const Duration(seconds: 10));

      expect(reports, 1);
    });
  });
}
