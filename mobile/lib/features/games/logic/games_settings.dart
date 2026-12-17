import 'package:flutter/foundation.dart';

import '../data/games_plan_storage.dart';
import '../models/game_kind.dart';
import '../models/games_plan.dart';
import 'day_key.dart';

/// The rules of the child's games, around a saved [GamesPlan]:
///
/// * The week runs from Saturday to Friday, with one game a week.
/// * The parent chooses next week's game. If not chosen when the week starts,
///   the game after this week's one (in [GameKind] order) is used.
/// * The parent cannot change this week's game, but can change its level and
///   open one extra game until the end of the week.
/// * The child has [defaultDailyMinutes] of play a day. The parent can add
///   up to [maxExtraMinutes] more for today only.
/// * A level left in the middle continues where it stopped, the same day
///   only, and only until today's play time is over.
///
/// Screens listen to it, and it saves through a [GamesPlanStorage].
class GamesSettings extends ChangeNotifier {
  GamesSettings(this._storage, {DateTime Function()? now})
    : _now = now ?? DateTime.now {
    _plan = _freshPlan(_now());
  }

  static const int defaultDailyMinutes = 15;
  static const int defaultDailySeconds = defaultDailyMinutes * 60;

  /// The most the parent can add for one day, so a day has at most
  /// 15 + 15 = 30 minutes of play.
  static const int maxExtraMinutes = 15;

  final GamesPlanStorage _storage;
  final DateTime Function() _now;
  late GamesPlan _plan;

  GameKind get weeklyGame => _plan.weeklyGame;
  GameKind? get nextWeekGame => _plan.nextWeekGame;
  GameKind? get extraGame => _plan.extraGame;

  /// The game used next week if the parent does not choose one.
  GameKind get automaticNextWeekGame => gameAfter(_plan.weeklyGame);

  /// The games the child can play this week: the weekly one first.
  List<GameKind> get openGames => [
    _plan.weeklyGame,
    if (_plan.extraGame != null) _plan.extraGame!,
  ];

  bool isOpen(GameKind game) => openGames.contains(game);

  /// The level (0, 1 or 2) the child plays in [game].
  int levelOf(GameKind game) => _plan.levelOf(game);

  /// Today's play time, with what the parent added.
  int get dailyLimitSeconds => defaultDailySeconds + _plan.bonusSeconds;
  int get usedSeconds => _plan.usedSeconds;
  int get remainingSeconds =>
      (dailyLimitSeconds - _plan.usedSeconds).clamp(0, dailyLimitSeconds);
  bool get isTimeUp => remainingSeconds == 0;

  /// The saved middle of [level] of [game] from today, or null.
  Map<String, Object?>? progressOf(GameKind game, int level) =>
      _plan.progress[GamesPlan.progressKey(game, level)];

  /// Keeps the middle of [level] of [game] for later today, or forgets it
  /// with null. Nothing is kept once today's time is over.
  Future<void> saveProgress(
    GameKind game,
    int level,
    Map<String, Object?>? snapshot,
  ) {
    _catchUp();
    final key = GamesPlan.progressKey(game, level);
    if (snapshot != null && isTimeUp) return Future.value();
    if (snapshot == null && !_plan.progress.containsKey(key)) {
      return Future.value();
    }
    final progress = {..._plan.progress};
    if (snapshot == null) {
      progress.remove(key);
    } else {
      progress[key] = snapshot;
    }
    return _update((plan) => plan.copyWith(progress: progress));
  }

  /// The game that comes after [game] in [GameKind] order, back to the first
  /// one after the last.
  static GameKind gameAfter(GameKind game) =>
      GameKind.values[(game.index + 1) % GameKind.values.length];

  /// Reads what was saved, then starts a new week or a new day if one began.
  /// Anything that cannot be read is replaced by a fresh plan.
  Future<void> load() async {
    GamesPlan? saved;
    try {
      saved = await _storage.read();
    } on Object {
      // Unreadable: a fresh plan is used.
    }
    _plan = saved ?? _freshPlan(_now());
    _catchUp();
    notifyListeners();
    await _save();
  }

  /// The parent chooses next week's game.
  Future<void> chooseNextWeekGame(GameKind game) =>
      _update((plan) => plan.copyWith(nextWeekGame: () => game));

  /// The parent opens [game] for the rest of the week, or closes the extra
  /// game with null. This week's game cannot be the extra one.
  Future<void> setExtraGame(GameKind? game) {
    if (game == _plan.weeklyGame) {
      throw ArgumentError.value(game, 'game', 'is already the weekly game');
    }
    return _update((plan) => plan.copyWith(extraGame: () => game));
  }

  /// The parent sets the level of [game], up or down.
  Future<void> setLevel(GameKind game, int level) {
    RangeError.checkValueInInterval(level, 0, game.levelCount - 1, 'level');
    return _update(
      (plan) => plan.copyWith(levels: {...plan.levels, game: level}),
    );
  }

  /// How many minutes the parent can still add today.
  int get addableMinutes =>
      (maxExtraMinutes - _plan.bonusSeconds ~/ 60).clamp(0, maxExtraMinutes);

  /// The parent adds play time for today only, from 1 minute up to
  /// [addableMinutes].
  Future<void> addTodayMinutes(int minutes) {
    _catchUp();
    if (minutes < 1) {
      throw ArgumentError.value(minutes, 'minutes', 'must be at least 1');
    }
    if (minutes > addableMinutes) {
      throw ArgumentError.value(
        minutes,
        'minutes',
        'must be at most $addableMinutes today',
      );
    }
    return _update(
      (plan) => plan.copyWith(bonusSeconds: plan.bonusSeconds + minutes * 60),
    );
  }

  /// One second of the child's play passed.
  Future<void> addPlayedSecond() {
    if (isTimeUp) {
      _catchUp();
      return Future.value();
    }
    return _update((plan) {
      final used = plan.usedSeconds + 1;
      final limit = defaultDailySeconds + plan.bonusSeconds;
      // When today's time is over, every level starts again from the start.
      return plan.copyWith(
        usedSeconds: used,
        progress: used >= limit ? const {} : null,
      );
    });
  }

  Future<void> _update(GamesPlan Function(GamesPlan plan) change) async {
    _catchUp();
    _plan = change(_plan);
    notifyListeners();
    await _save();
  }

  // Starts a new week and a new day when the calendar moved on. Returns true
  // if something changed.
  bool _catchUp() {
    final now = _now();
    var plan = _plan;

    final week = weekKey(now);
    if (plan.weekKey != week) {
      plan = plan.copyWith(
        weekKey: week,
        weeklyGame: plan.nextWeekGame ?? gameAfter(plan.weeklyGame),
        nextWeekGame: () => null,
        extraGame: () => null,
      );
    }

    final day = dayKey(now);
    if (plan.dayKey != day) {
      plan = plan.copyWith(
        dayKey: day,
        usedSeconds: 0,
        bonusSeconds: 0,
        progress: const {},
      );
    }

    // Saved levels never outlive today's play time.
    final limit = defaultDailySeconds + plan.bonusSeconds;
    if (plan.usedSeconds >= limit && plan.progress.isNotEmpty) {
      plan = plan.copyWith(progress: const {});
    }

    if (identical(plan, _plan)) return false;
    _plan = plan;
    notifyListeners();
    return true;
  }

  Future<void> _save() async {
    try {
      await _storage.write(_plan);
    } on Object {
      // Saving is best effort: the plan still works until the app closes.
    }
  }

  static GamesPlan _freshPlan(DateTime now) => GamesPlan(
    weekKey: weekKey(now),
    weeklyGame: GameKind.values.first,
    dayKey: dayKey(now),
  );
}
