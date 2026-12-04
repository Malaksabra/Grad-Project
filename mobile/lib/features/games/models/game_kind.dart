import '../games_images.dart';
import '../games_texts.dart';
import 'circuit_level.dart';
import 'color_code_level.dart';
import 'game_level.dart';
import 'odd_one_out_level.dart';
import 'puzzle_level.dart';

/// The games of the section. Add a new game here first.
enum GameKind { memory, puzzle, oddOneOut, circuit, colorCode }

/// What the levels page shows about one level, for any game.
class LevelSummary {
  const LevelSummary({required this.countText, this.seconds});

  /// For example "6 كروت" or "3 جولات".
  final String countText;

  /// The time of the level, or null if the game has no clock.
  final int? seconds;
}

extension GameKindInfo on GameKind {
  String get title => switch (this) {
    GameKind.memory => GamesTexts.memoryCardsTitle,
    GameKind.puzzle => GamesTexts.puzzleTitle,
    GameKind.oddOneOut => GamesTexts.oddOneOutTitle,
    GameKind.circuit => GamesTexts.circuitTitle,
    GameKind.colorCode => GamesTexts.colorCodeTitle,
  };

  String get image => switch (this) {
    GameKind.memory => GamesImages.memoryCards,
    GameKind.puzzle => GamesImages.puzzleCards,
    GameKind.oddOneOut => GamesImages.oddOneOutCards,
    GameKind.circuit => GamesImages.circuitCards,
    GameKind.colorCode => GamesImages.colorCodeCards,
  };

  int get levelCount => switch (this) {
    GameKind.memory => GameLevel.all.length,
    GameKind.puzzle => PuzzleLevel.all.length,
    GameKind.oddOneOut => OddOneOutLevel.all.length,
    GameKind.circuit => CircuitLevel.all.length,
    GameKind.colorCode => ColorCodeLevel.all.length,
  };

  LevelSummary levelSummary(int index) {
    RangeError.checkValueInInterval(index, 0, levelCount - 1, 'index');
    return switch (this) {
      GameKind.memory => LevelSummary(
        countText: GamesTexts.cardsCount(GameLevel.all[index].cardCount),
        seconds: GameLevel.all[index].seconds,
      ),
      GameKind.puzzle => LevelSummary(
        countText: GamesTexts.piecesCount(PuzzleLevel.all[index].pieceCount),
        seconds: PuzzleLevel.all[index].seconds,
      ),
      GameKind.oddOneOut => LevelSummary(
        countText: GamesTexts.roundsCount(OddOneOutLevel.all[index].rounds),
        seconds: OddOneOutLevel.all[index].seconds,
      ),
      GameKind.circuit => LevelSummary(
        countText: GamesTexts.tilesCount(CircuitLevel.all[index].tileCount),
        seconds: CircuitLevel.all[index].seconds,
      ),
      GameKind.colorCode => LevelSummary(
        countText: GamesTexts.codeSummary(
          ColorCodeLevel.all[index].colors,
          ColorCodeLevel.all[index].attempts,
        ),
        seconds: ColorCodeLevel.all[index].seconds,
      ),
    };
  }
}
