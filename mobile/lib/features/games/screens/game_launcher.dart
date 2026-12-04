import 'package:flutter/material.dart';

import '../models/game_kind.dart';
import 'memory_game_screen.dart';
import 'odd_one_out_game_screen.dart';
import 'puzzle_game_screen.dart';

/// The page that plays [game] at [levelIndex] (0, 1 or 2).
/// Used by the parent's pages and by the child's page.
///
/// [onFinished] is called each time a round ends: true if the child won.
Widget buildGameScreen(
  GameKind game,
  int levelIndex, {
  ValueChanged<bool>? onFinished,
}) {
  return switch (game) {
    GameKind.memory => MemoryGameScreen(
      levelIndex: levelIndex,
      onFinished: onFinished,
    ),
    GameKind.puzzle => PuzzleGameScreen(
      levelIndex: levelIndex,
      onFinished: onFinished,
    ),
    GameKind.oddOneOut => OddOneOutGameScreen(
      levelIndex: levelIndex,
      onFinished: onFinished,
    ),
  };
}
