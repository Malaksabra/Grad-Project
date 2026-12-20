import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/core/feedback/reaction_overlay.dart';
import 'package:grad_project/features/games/games_texts.dart';
import 'package:grad_project/features/games/logic/color_code_game.dart';
import 'package:grad_project/features/games/models/color_code_level.dart';
import 'package:grad_project/features/games/models/game_kind.dart';
import 'package:grad_project/features/games/screens/color_code_game_screen.dart';
import 'package:grad_project/features/games/screens/game_launcher.dart';

const _r = Hint.right;
const _e = Hint.elsewhere;
const _m = Hint.missing;

ColorCodeGame _game(ColorCodeLevel level, int seed) => ColorCodeGame(
  codeLength: level.codeLength,
  colorCount: level.colors,
  allowRepeats: level.allowRepeats,
  attempts: level.attempts,
  seconds: level.seconds,
  random: Random(seed),
);

void _enter(ColorCodeGame game, List<int> colors) {
  for (final color in colors) {
    game.addColor(color);
  }
}

/// A full row that is not the code.
List<int> _wrongRow(ColorCodeGame game) {
  final row = List.of(game.code);
  row[0] = (row[0] + 1) % game.colorCount;
  return row;
}

void main() {
  group('hints', () {
    test('right places, other places and missing colors', () {
      expect(ColorCodeGame.hintsFor([0, 1, 2, 3], [0, 2, 1, 5]), [
        _r,
        _e,
        _e,
        _m,
      ]);
    });

    test('a color hidden once gets one hint only', () {
      expect(ColorCodeGame.hintsFor([0, 1, 2, 3], [4, 0, 0, 5]), [
        _m,
        _e,
        _m,
        _m,
      ]);
      // The right place wins over another place.
      expect(ColorCodeGame.hintsFor([0, 1, 2, 3], [0, 0, 4, 5]), [
        _r,
        _m,
        _m,
        _m,
      ]);
    });

    test('a color hidden twice can get two hints', () {
      expect(ColorCodeGame.hintsFor([1, 1, 2, 3], [0, 4, 1, 1]), [
        _m,
        _m,
        _e,
        _e,
      ]);
    });
  });

  for (var l = 0; l < ColorCodeLevel.all.length; l++) {
    final level = ColorCodeLevel.all[l];
    test('level ${l + 1}: the code fits the level', () {
      for (var seed = 0; seed < 50; seed++) {
        final code = _game(level, seed).code;
        expect(code.length, level.codeLength);
        expect(code.every((c) => c >= 0 && c < level.colors), isTrue);
        if (!level.allowRepeats) {
          expect(code.toSet().length, code.length, reason: 'seed $seed');
        }
      }
    });
  }

  test('filling, removing and confirming a row', () {
    final game = _game(ColorCodeLevel.all[0], 1);
    expect(game.confirm(), CodeAction.ignored);
    expect(game.removeAt(0), CodeAction.ignored);

    _enter(game, [0, 1]);
    expect(game.row, [0, 1]);
    expect(game.removeAt(0), CodeAction.changed);
    expect(game.row, [1]);
    expect(game.confirm(), CodeAction.ignored);

    game.addColor(2);
    game.addColor(3);
    expect(game.isRowFull, isTrue);
    expect(game.addColor(0), CodeAction.ignored);
  });

  test('guessing the code wins', () {
    final game = _game(ColorCodeLevel.all[1], 2);
    _enter(game, _wrongRow(game));
    expect(game.confirm(), CodeAction.checked);
    expect(game.guessesLeft, ColorCodeLevel.all[1].attempts - 1);

    _enter(game, game.code);
    expect(game.confirm(), CodeAction.solved);
    expect(game.status, ColorCodeStatus.won);
    expect(game.addColor(0), CodeAction.ignored);
  });

  test('the last wrong guess ends the game', () {
    final level = ColorCodeLevel.all[2];
    final game = _game(level, 3);
    for (var i = 0; i < level.attempts - 1; i++) {
      _enter(game, _wrongRow(game));
      expect(game.confirm(), CodeAction.checked);
    }
    _enter(game, _wrongRow(game));
    expect(game.confirm(), CodeAction.outOfGuesses);
    expect(game.status, ColorCodeStatus.outOfGuesses);
  });

  test('the time runs only after the first color, then ends the game', () {
    final game = _game(ColorCodeLevel.all[0], 4);
    game.tick();
    expect(game.remainingSeconds, ColorCodeLevel.all[0].seconds);

    game.addColor(0);
    for (var i = 0; i < ColorCodeLevel.all[0].seconds; i++) {
      game.tick();
    }
    expect(game.status, ColorCodeStatus.timeUp);
  });

  test('a round in the middle can be continued', () {
    final first = _game(ColorCodeLevel.all[1], 5);
    _enter(first, _wrongRow(first));
    first.confirm();
    first.addColor(4);
    first.tick();

    final again = _game(ColorCodeLevel.all[1], 77);
    expect(again.restore(first.snapshot()!), isTrue);

    expect(again.code, first.code);
    expect(again.guesses.single.colors, first.guesses.single.colors);
    expect(again.guesses.single.hints, first.guesses.single.hints);
    expect(again.row, [4]);
    expect(again.remainingSeconds, first.remainingSeconds);
  });

  test('a snapshot of another level is refused', () {
    final big = _game(ColorCodeLevel.all[1], 6);
    big.addColor(0);
    final small = _game(ColorCodeLevel.all[0], 6);
    final code = small.code;

    expect(small.restore(big.snapshot()!), isFalse);
    expect(small.code, code);
  });

  group('screen', () {
    void tall(WidgetTester tester) {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    Future<void> tapColors(WidgetTester tester, List<int> colors) async {
      for (final color in colors) {
        await tester.tap(find.byKey(ValueKey('color_$color')));
        await tester.pump();
      }
    }

    testWidgets('the launcher opens the color code game', (tester) async {
      expect(
        buildGameScreen(GameKind.colorCode, 0),
        isA<ColorCodeGameScreen>(),
      );
    });

    testWidgets('a wrong guess shows hints, the right one wins once', (
      tester,
    ) async {
      tall(tester);
      final results = <bool>[];
      await tester.pumpWidget(
        MaterialApp(
          home: ColorCodeGameScreen(
            levelIndex: 0,
            random: Random(9),
            onFinished: results.add,
          ),
        ),
      );
      final mirror = _game(ColorCodeLevel.all[0], 9);

      await tapColors(tester, _wrongRow(mirror));
      await tester.tap(find.text(GamesTexts.codeConfirm));
      await tester.pump();
      final right = ColorCodeGame.hintsFor(
        mirror.code,
        _wrongRow(mirror),
      ).where((h) => h == Hint.right).length;
      await tester.pump(const Duration(milliseconds: 300));
      // A color in its place: balloons. None: "try again".
      expect(
        right > 0
            ? find.byKey(const ValueKey('reaction_balloons'))
            : find.text(ReactionTexts.tryAgain),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 2));

      await tapColors(tester, mirror.code);
      await tester.tap(find.text(GamesTexts.codeConfirm));
      await tester.pump();

      expect(find.text(GamesTexts.won), findsOneWidget);
      expect(find.text(GamesTexts.playAgain), findsOneWidget);
      expect(results, [true]);
    });

    testWidgets('tapping a color in the row takes it out', (tester) async {
      tall(tester);
      await tester.pumpWidget(
        const MaterialApp(home: ColorCodeGameScreen(levelIndex: 0)),
      );
      await tapColors(tester, [0, 1]);

      await tester.tap(find.byKey(const ValueKey('slot_0')));
      await tester.pump();

      // Taking a color out is not a guess, so no reaction.
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('reaction_balloons')), findsNothing);
      expect(find.text(ReactionTexts.tryAgain), findsNothing);
    });

    testWidgets('when the guesses run out it shows the code and a loss', (
      tester,
    ) async {
      tall(tester);
      final results = <bool>[];
      await tester.pumpWidget(
        MaterialApp(
          home: ColorCodeGameScreen(
            levelIndex: 0,
            random: Random(10),
            onFinished: results.add,
          ),
        ),
      );
      final mirror = _game(ColorCodeLevel.all[0], 10);
      for (var i = 0; i < ColorCodeLevel.all[0].attempts; i++) {
        await tapColors(tester, _wrongRow(mirror));
        await tester.tap(find.text(GamesTexts.codeConfirm));
        await tester.pump();
      }

      expect(find.text(GamesTexts.codeOutOfGuesses), findsOneWidget);
      expect(find.text(GamesTexts.codeWas), findsOneWidget);
      expect(find.text(GamesTexts.tryAgain), findsOneWidget);
      expect(results, [false]);
    });

    testWidgets('when the level time is up it reports a loss', (tester) async {
      tall(tester);
      final results = <bool>[];
      await tester.pumpWidget(
        MaterialApp(
          home: ColorCodeGameScreen(levelIndex: 0, onFinished: results.add),
        ),
      );
      await tapColors(tester, [0]);
      await tester.pump(const Duration(seconds: 241));

      expect(find.text(GamesTexts.timeUp), findsOneWidget);
      expect(results, [false]);
    });
  });
}
