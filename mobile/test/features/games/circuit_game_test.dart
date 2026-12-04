import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/games/games_texts.dart';
import 'package:grad_project/features/games/logic/circuit_game.dart';
import 'package:grad_project/features/games/models/circuit_level.dart';
import 'package:grad_project/features/games/models/game_kind.dart';
import 'package:grad_project/features/games/screens/circuit_game_screen.dart';
import 'package:grad_project/features/games/screens/game_launcher.dart';

CircuitGame _game(CircuitLevel level, int seed) => CircuitGame(
  size: level.size,
  turnedTiles: level.turnedTiles,
  fillEmpty: level.fillEmpty,
  seconds: level.seconds,
  random: Random(seed),
);

/// The taps that turn every tile of the path the right way, in order.
List<int> _solvingTaps(CircuitGame game) {
  final taps = <int>[];
  game.solution.forEach((index, sides) {
    final tile = game.tileAt(index);
    if (!tile.canTurn) return;
    var turns = tile.turns;
    while (CircuitGame.turn(tile.sides, turns - tile.turns) != sides) {
      turns++;
      taps.add(index);
    }
  });
  return taps;
}

/// Turns the path tiles until the lamp lights.
void _solve(CircuitGame game) {
  for (final index in _solvingTaps(game)) {
    if (game.status != CircuitStatus.playing) return;
    game.tap(index);
  }
}

void main() {
  test('turning a side goes clockwise and comes back after four turns', () {
    expect(CircuitGame.turn(Side.north, 1), Side.east);
    expect(CircuitGame.turn(Side.west, 1), Side.north);
    expect(CircuitGame.turn(Side.north | Side.east, 2), Side.south | Side.west);
    expect(
      CircuitGame.turn(Side.north | Side.south, 4),
      Side.north | Side.south,
    );
  });

  for (var l = 0; l < CircuitLevel.all.length; l++) {
    final level = CircuitLevel.all[l];

    test('level ${l + 1}: every board starts unsolved and can be solved', () {
      for (var seed = 0; seed < 60; seed++) {
        final game = _game(level, seed);
        final kinds = [
          for (var i = 0; i < game.tileCount; i++) game.tileAt(i).kind,
        ];

        expect(kinds.where((k) => k == TileKind.start).length, 1);
        expect(kinds.where((k) => k == TileKind.end).length, 1);
        expect(game.isPowered(game.startIndex), isTrue);
        expect(game.isPowered(game.endIndex), isFalse);
        // Tiles off the path are empty on the easy level, and get pipes
        // on the others.
        for (var i = 0; i < game.tileCount; i++) {
          if (game.solution.containsKey(i)) continue;
          expect(
            kinds[i] == TileKind.empty,
            !level.fillEmpty,
            reason: 'seed $seed',
          );
        }
        // At least one tile of the path is turned the wrong way.
        expect(_solvingTaps(game), isNotEmpty, reason: 'seed $seed');

        _solve(game);
        expect(game.status, CircuitStatus.won, reason: 'seed $seed');
      }
    });
  }

  test('the start, the end and empty tiles cannot be turned', () {
    final game = _game(CircuitLevel.all[0], 1);
    for (var i = 0; i < game.tileCount; i++) {
      if (game.tileAt(i).canTurn) continue;
      final before = game.tileAt(i).turns;
      expect(game.tap(i), CircuitTapOutcome.ignored);
      expect(game.tileAt(i).turns, before);
    }
    expect(game.hasStarted, isFalse);
  });

  test('the time runs only after the first turn, then ends the game', () {
    final game = _game(CircuitLevel.all[0], 2);
    game.tick();
    expect(game.remainingSeconds, CircuitLevel.all[0].seconds);

    game.tap(_solvingTaps(game).first);
    for (var i = 0; i < CircuitLevel.all[0].seconds; i++) {
      game.tick();
    }
    expect(game.status, CircuitStatus.timeUp);
    expect(game.tap(_solvingTaps(game).first), CircuitTapOutcome.ignored);
  });

  test('restart deals a new board with the full time', () {
    final game = _game(CircuitLevel.all[1], 3);
    _solve(game);
    game.restart();

    expect(game.status, CircuitStatus.playing);
    expect(game.hasStarted, isFalse);
    expect(game.remainingSeconds, CircuitLevel.all[1].seconds);
    expect(game.isPowered(game.endIndex), isFalse);
  });

  test('a round in the middle can be continued', () {
    final first = _game(CircuitLevel.all[1], 4);
    first.tap(_solvingTaps(first).first);
    first.tick();

    final again = _game(CircuitLevel.all[1], 99);
    expect(again.restore(first.snapshot()!), isTrue);

    for (var i = 0; i < first.tileCount; i++) {
      expect(again.tileAt(i).kind, first.tileAt(i).kind);
      expect(again.tileAt(i).turns, first.tileAt(i).turns);
      expect(again.isPowered(i), first.isPowered(i));
    }
    expect(again.remainingSeconds, first.remainingSeconds);
  });

  test('nothing to keep before the first turn or after a win', () {
    final game = _game(CircuitLevel.all[0], 5);
    expect(game.snapshot(), isNull);
    _solve(game);
    expect(game.snapshot(), isNull);
  });

  test('a snapshot of another level is refused', () {
    final big = _game(CircuitLevel.all[2], 6);
    big.tap(_solvingTaps(big).first);
    final small = _game(CircuitLevel.all[0], 6);

    expect(small.restore(big.snapshot()!), isFalse);
  });

  group('screen', () {
    void tall(WidgetTester tester) {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('the launcher opens the circuit game', (tester) async {
      expect(buildGameScreen(GameKind.circuit, 0), isA<CircuitGameScreen>());
    });

    testWidgets('tapping the tiles lights the lamp and reports a win once', (
      tester,
    ) async {
      tall(tester);
      final results = <bool>[];
      await tester.pumpWidget(
        MaterialApp(
          home: CircuitGameScreen(
            levelIndex: 0,
            random: Random(7),
            onFinished: results.add,
          ),
        ),
      );
      expect(find.text(GamesTexts.circuitMessageStart), findsOneWidget);
      expect(find.text('3:00'), findsOneWidget);

      // The same board as the screen's, to know the right taps.
      final mirror = _game(CircuitLevel.all[0], 7);
      for (final index in _solvingTaps(mirror)) {
        if (mirror.status != CircuitStatus.playing) break;
        mirror.tap(index);
        await tester.tap(find.byKey(ValueKey('tile_$index')));
        await tester.pump(const Duration(milliseconds: 200));
      }

      expect(find.text(GamesTexts.won), findsOneWidget);
      expect(find.text(GamesTexts.playAgain), findsOneWidget);
      expect(results, [true]);
    });

    testWidgets('when the level time is up it reports a loss', (tester) async {
      tall(tester);
      final results = <bool>[];
      await tester.pumpWidget(
        MaterialApp(
          home: CircuitGameScreen(
            levelIndex: 0,
            random: Random(8),
            onFinished: results.add,
          ),
        ),
      );
      final mirror = _game(CircuitLevel.all[0], 8);
      await tester.tap(
        find.byKey(ValueKey('tile_${_solvingTaps(mirror).first}')),
      );
      await tester.pump(const Duration(seconds: 181));

      expect(find.text(GamesTexts.timeUp), findsOneWidget);
      expect(find.text(GamesTexts.tryAgain), findsOneWidget);
      expect(results, [false]);
    });
  });
}
