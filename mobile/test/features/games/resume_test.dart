import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/games/data/games_plan_storage.dart';
import 'package:grad_project/features/games/games_texts.dart';
import 'package:grad_project/features/games/logic/games_settings.dart';
import 'package:grad_project/features/games/logic/memory_game.dart';
import 'package:grad_project/features/games/logic/odd_one_out_game.dart';
import 'package:grad_project/features/games/logic/puzzle_game.dart';
import 'package:grad_project/features/games/models/game_kind.dart';
import 'package:grad_project/features/games/models/games_plan.dart';
import 'package:grad_project/features/games/screens/child_game_screen.dart';
import 'package:grad_project/features/games/screens/memory_game_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Saved data goes through JSON on the phone, so the tests do the same.
Map<String, Object?> _throughJson(Map<String, Object?> data) =>
    jsonDecode(jsonEncode(data)) as Map<String, Object?>;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('memory game', () {
    MemoryGame game([int seed = 1]) => MemoryGame(
      images: const ['a', 'b', 'c', 'd'],
      pairs: 3,
      seconds: 60,
      random: Random(seed),
    );

    test('nothing to keep before the first card or after the end', () {
      final fresh = game();
      expect(fresh.snapshot(), isNull);
    });

    test('continues with the same cards, matches and time', () {
      final first = game();
      final card = first.cards.first;
      final twin = first.cards.firstWhere(
        (c) => c.id != card.id && c.image == card.image,
      );
      first.flip(card.id);
      first.flip(twin.id);
      // A card turned but not matched yet is kept face down.
      final lonely = first.cards.firstWhere((c) => !c.isMatched);
      first.flip(lonely.id);
      for (var i = 0; i < 7; i++) {
        first.tick();
      }

      final again = game(99);
      expect(again.restore(_throughJson(first.snapshot()!)), isTrue);

      expect(again.cards.map((c) => c.image), first.cards.map((c) => c.image));
      expect(again.cards[card.id].isMatched, isTrue);
      expect(again.cards[twin.id].isMatched, isTrue);
      expect(again.cards[lonely.id].isFaceUp, isFalse);
      expect(again.remainingSeconds, 53);
      expect(again.hasStarted, isTrue);
      expect(again.status, MemoryStatus.playing);
    });

    test('a snapshot of another level is refused', () {
      final big = MemoryGame(
        images: const ['a', 'b', 'c', 'd'],
        pairs: 4,
        seconds: 60,
        random: Random(1),
      );
      big.flip(0);
      final small = game();
      final before = small.cards.map((c) => c.image).toList();

      expect(small.restore(big.snapshot()!), isFalse);
      expect(small.cards.map((c) => c.image), before);
    });
  });

  group('puzzle game', () {
    PuzzleGame game([int seed = 1]) => PuzzleGame(
      images: const ['a.jpg', 'b.jpg'],
      rows: 2,
      columns: 2,
      seconds: 60,
      random: Random(seed),
    );

    test('continues with the same picture, pieces and time', () {
      final first = game();
      // Swap two pieces that do not finish the picture.
      first.tap(0);
      first.tap(1);
      if (first.status == PuzzleStatus.won) return;
      first.tick();
      first.tick();
      // A chosen piece is not kept.
      first.tap(2);

      final again = game(42);
      expect(again.restore(_throughJson(first.snapshot()!)), isTrue);

      expect(again.image, first.image);
      for (var i = 0; i < 4; i++) {
        expect(again.pieceAt(i), first.pieceAt(i));
      }
      expect(again.remainingSeconds, 58);
      expect(again.selectedPosition, isNull);
    });

    test('pieces that repeat are refused', () {
      expect(
        game().restore({
          'image': 'a.jpg',
          'pieces': [0, 0, 1, 2],
          'remaining': 30,
        }),
        isFalse,
      );
    });
  });

  group('odd one out game', () {
    OddOneOutGame game([int seed = 3]) => OddOneOutGame(
      groupA: const ['f1', 'f2', 'f3', 'f4'],
      groupB: const ['v1', 'v2', 'v3', 'v4'],
      itemsPerRound: 4,
      rounds: 3,
      seconds: 60,
      random: Random(seed),
    );

    int odd(OddOneOutGame g) => g.items.indexWhere((i) => i.isOdd);
    int wrong(OddOneOutGame g) => g.items.indexWhere((i) => !i.isOdd);

    test('continues the same round with the wrong picks shown', () {
      final first = game();
      first.pick(wrong(first));
      first.tick();

      final again = game(7);
      expect(again.restore(_throughJson(first.snapshot()!)), isTrue);

      expect(again.round, 0);
      expect(again.items.map((i) => i.image), first.items.map((i) => i.image));
      expect(again.items[wrong(first)].isWrongPick, isTrue);
      expect(again.remainingSeconds, 59);
    });

    test('a solved round goes on to the next round', () {
      final first = game();
      first.pick(odd(first));

      final again = game(7);
      expect(again.restore(_throughJson(first.snapshot()!)), isTrue);

      expect(again.round, 1);
      expect(again.isRoundSolved, isFalse);
    });
  });

  group('settings keep a level for today only', () {
    late DateTime now;
    late InMemoryGamesPlanStorage storage;
    const snapshot = <String, Object?>{'remaining': 30};

    setUp(() {
      now = DateTime(2026, 11, 7, 10);
      storage = InMemoryGamesPlanStorage();
    });

    Future<GamesSettings> loaded() async {
      final settings = GamesSettings(storage, now: () => now);
      await settings.load();
      return settings;
    }

    test('keeps a level, and forgets it when asked', () async {
      final settings = await loaded();
      await settings.saveProgress(GameKind.memory, 1, snapshot);

      expect((await loaded()).progressOf(GameKind.memory, 1), snapshot);
      expect(settings.progressOf(GameKind.memory, 0), isNull);

      await settings.saveProgress(GameKind.memory, 1, null);
      expect((await loaded()).progressOf(GameKind.memory, 1), isNull);
    });

    test('a new day starts every level again', () async {
      final settings = await loaded();
      await settings.saveProgress(GameKind.puzzle, 0, snapshot);

      now = DateTime(2026, 11, 8, 9);
      expect((await loaded()).progressOf(GameKind.puzzle, 0), isNull);
    });

    test('when today\'s time is over every level starts again, even if '
        'the parent adds time', () async {
      final settings = await loaded();
      await settings.saveProgress(GameKind.memory, 0, snapshot);
      for (var i = 0; i < GamesSettings.defaultDailySeconds; i++) {
        await settings.addPlayedSecond();
      }
      expect(settings.progressOf(GameKind.memory, 0), isNull);

      await settings.addTodayMinutes(5);
      expect(settings.progressOf(GameKind.memory, 0), isNull);
    });

    test('nothing is kept once the time is over', () async {
      storage = InMemoryGamesPlanStorage(
        const GamesPlan(
          weekKey: '2026-11-07',
          weeklyGame: GameKind.memory,
          dayKey: '2026-11-07',
          usedSeconds: GamesSettings.defaultDailySeconds,
        ),
      );
      final settings = await loaded();
      await settings.saveProgress(GameKind.memory, 0, snapshot);

      expect(settings.progressOf(GameKind.memory, 0), isNull);
    });
  });

  testWidgets('the child leaves a level and finds it the same way', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final storage = InMemoryGamesPlanStorage(
      const GamesPlan(
        weekKey: '2026-11-07',
        weeklyGame: GameKind.memory,
        dayKey: '2026-11-07',
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: ChildGameScreen(
          storage: storage,
          now: () => DateTime(2026, 11, 7, 10),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> openGame() async {
      await tester.tap(find.text(GamesTexts.memoryCardsTitle));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    await openGame();
    await tester.tap(find.text(GamesTexts.practicePlay));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('card_0')));
    await tester.pump(const Duration(seconds: 3));
    final saved =
        storage.saved!.progress[GamesPlan.progressKey(GameKind.memory, 0)];
    expect(saved, isNotNull);
    final images = saved!['images'];

    // Leave with the back button, then come back.
    await tester.tap(find.byIcon(Icons.arrow_back).first);
    await tester.pumpAndSettle();
    expect(find.byType(MemoryGameScreen), findsNothing);

    // A level left in the middle opens right away, without the practice.
    await openGame();
    // The level time did not move while the child was away.
    expect(find.text('1:57'), findsOneWidget);
    expect(
      storage.saved!.progress[GamesPlan.progressKey(
        GameKind.memory,
        0,
      )]!['images'],
      images,
    );
  });
}
