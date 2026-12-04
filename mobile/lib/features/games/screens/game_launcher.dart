import 'package:flutter/material.dart';

import '../models/game_kind.dart';
import 'circuit_game_screen.dart';
import 'color_code_game_screen.dart';
import 'memory_game_screen.dart';
import 'odd_one_out_game_screen.dart';
import 'puzzle_game_screen.dart';

/// The page that plays [game] at [levelIndex] (0, 1 or 2).
/// Used by the parent's pages and by the child's page.
///
/// [onFinished] is called each time a round ends: true if the child won.
/// [savedProgress] continues a level left in the middle, and [onProgress]
/// gets a snapshot each time the round changes (see the game screens).
Widget buildGameScreen(
  GameKind game,
  int levelIndex, {
  ValueChanged<bool>? onFinished,
  Map<String, Object?>? savedProgress,
  ValueChanged<Map<String, Object?>?>? onProgress,
}) {
  return switch (game) {
    GameKind.colorCode => ColorCodeGameScreen(
      levelIndex: levelIndex,
      onFinished: onFinished,
      savedProgress: savedProgress,
      onProgress: onProgress,
    ),
    GameKind.circuit => CircuitGameScreen(
      levelIndex: levelIndex,
      onFinished: onFinished,
      savedProgress: savedProgress,
      onProgress: onProgress,
    ),
    GameKind.memory => MemoryGameScreen(
      levelIndex: levelIndex,
      onFinished: onFinished,
      savedProgress: savedProgress,
      onProgress: onProgress,
    ),
    GameKind.puzzle => PuzzleGameScreen(
      levelIndex: levelIndex,
      onFinished: onFinished,
      savedProgress: savedProgress,
      onProgress: onProgress,
    ),
    GameKind.oddOneOut => OddOneOutGameScreen(
      levelIndex: levelIndex,
      onFinished: onFinished,
      savedProgress: savedProgress,
      onProgress: onProgress,
    ),
  };
}
