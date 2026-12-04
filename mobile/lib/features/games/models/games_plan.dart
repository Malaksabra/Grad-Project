import 'game_kind.dart';

/// Everything the parent set for the child's games, and how much the child
/// played today. It is a plain value: [GamesSettings] changes it and saves it.
class GamesPlan {
  const GamesPlan({
    required this.weekKey,
    required this.weeklyGame,
    this.nextWeekGame,
    this.extraGame,
    this.levels = const {},
    required this.dayKey,
    this.usedSeconds = 0,
    this.bonusSeconds = 0,
  });

  /// The Saturday that started the week of [weeklyGame], like "2026-11-07".
  final String weekKey;

  /// The game of this week. The parent cannot change it during the week.
  final GameKind weeklyGame;

  /// The game the parent chose for next week, or null if not chosen yet.
  final GameKind? nextWeekGame;

  /// A second game the parent opened for the rest of this week, or null.
  final GameKind? extraGame;

  /// The level (0, 1 or 2) the parent set for each game. A missing game uses
  /// the first level.
  final Map<GameKind, int> levels;

  /// The day [usedSeconds] and [bonusSeconds] belong to, like "2026-11-07".
  final String dayKey;

  /// How many seconds the child played on [dayKey].
  final int usedSeconds;

  /// Extra seconds the parent added for [dayKey] only.
  final int bonusSeconds;

  int levelOf(GameKind game) =>
      (levels[game] ?? 0).clamp(0, game.levelCount - 1).toInt();

  GamesPlan copyWith({
    String? weekKey,
    GameKind? weeklyGame,
    GameKind? Function()? nextWeekGame,
    GameKind? Function()? extraGame,
    Map<GameKind, int>? levels,
    String? dayKey,
    int? usedSeconds,
    int? bonusSeconds,
  }) {
    return GamesPlan(
      weekKey: weekKey ?? this.weekKey,
      weeklyGame: weeklyGame ?? this.weeklyGame,
      nextWeekGame: nextWeekGame == null ? this.nextWeekGame : nextWeekGame(),
      extraGame: extraGame == null ? this.extraGame : extraGame(),
      levels: levels ?? this.levels,
      dayKey: dayKey ?? this.dayKey,
      usedSeconds: usedSeconds ?? this.usedSeconds,
      bonusSeconds: bonusSeconds ?? this.bonusSeconds,
    );
  }

  Map<String, Object?> toJson() => {
    'weekKey': weekKey,
    'weeklyGame': weeklyGame.name,
    'nextWeekGame': nextWeekGame?.name,
    'extraGame': extraGame?.name,
    'levels': {for (final e in levels.entries) e.key.name: e.value},
    'dayKey': dayKey,
    'usedSeconds': usedSeconds,
    'bonusSeconds': bonusSeconds,
  };

  /// Reads a saved plan. Throws [FormatException] if it cannot be read.
  static GamesPlan fromJson(Map<String, Object?> json) {
    GameKind? game(Object? name) {
      if (name == null) return null;
      for (final kind in GameKind.values) {
        if (kind.name == name) return kind;
      }
      return null;
    }

    final weekly = game(json['weeklyGame']);
    final week = json['weekKey'];
    final day = json['dayKey'];
    if (weekly == null || week is! String || day is! String) {
      throw const FormatException('Not a saved games plan');
    }

    final levels = <GameKind, int>{};
    final rawLevels = json['levels'];
    if (rawLevels is Map) {
      rawLevels.forEach((name, level) {
        final kind = game(name);
        if (kind != null && level is int) levels[kind] = level;
      });
    }

    int count(Object? value) => value is int && value > 0 ? value : 0;

    return GamesPlan(
      weekKey: week,
      weeklyGame: weekly,
      nextWeekGame: game(json['nextWeekGame']),
      extraGame: game(json['extraGame']),
      levels: levels,
      dayKey: day,
      usedSeconds: count(json['usedSeconds']),
      bonusSeconds: count(json['bonusSeconds']),
    );
  }
}
