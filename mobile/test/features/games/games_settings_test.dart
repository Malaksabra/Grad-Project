import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/games/data/games_plan_storage.dart';
import 'package:grad_project/features/games/logic/games_settings.dart';
import 'package:grad_project/features/games/models/game_kind.dart';
import 'package:grad_project/features/games/models/games_plan.dart';

class _BrokenStorage implements GamesPlanStorage {
  @override
  Future<GamesPlan?> read() async => throw StateError('cannot read');

  @override
  Future<void> write(GamesPlan plan) async => throw StateError('cannot write');
}

// 2026-11-07 is a Saturday.
final DateTime _saturday = DateTime(2026, 11, 7, 10);

void main() {
  late DateTime now;
  late InMemoryGamesPlanStorage storage;

  GamesSettings make([GamesPlanStorage? other]) =>
      GamesSettings(other ?? storage, now: () => now);

  Future<GamesSettings> loaded([GamesPlanStorage? other]) async {
    final settings = make(other);
    await settings.load();
    return settings;
  }

  setUp(() {
    now = _saturday;
    storage = InMemoryGamesPlanStorage();
  });

  group('a fresh plan', () {
    test(
      'starts with the first game, its first level, and 15 minutes',
      () async {
        final settings = await loaded();

        expect(settings.weeklyGame, GameKind.values.first);
        expect(settings.extraGame, isNull);
        expect(settings.nextWeekGame, isNull);
        expect(settings.openGames, [GameKind.values.first]);
        expect(settings.levelOf(GameKind.memory), 0);
        expect(settings.dailyLimitSeconds, 15 * 60);
        expect(settings.remainingSeconds, 15 * 60);
        expect(settings.isTimeUp, isFalse);
      },
    );

    test('is saved after loading', () async {
      await loaded();
      expect(storage.saved, isNotNull);
    });

    test('broken storage still gives a working plan', () async {
      final settings = await loaded(_BrokenStorage());
      await settings.setLevel(GameKind.memory, 2);

      expect(settings.levelOf(GameKind.memory), 2);
    });
  });

  group('daily time', () {
    test('played seconds lower the remaining time until it is up', () async {
      final settings = await loaded();
      for (var i = 0; i < 15 * 60; i++) {
        await settings.addPlayedSecond();
      }

      expect(settings.remainingSeconds, 0);
      expect(settings.isTimeUp, isTrue);

      await settings.addPlayedSecond();
      expect(settings.usedSeconds, 15 * 60);
    });

    test('the parent adds time for today only', () async {
      final settings = await loaded();
      for (var i = 0; i < 15 * 60; i++) {
        await settings.addPlayedSecond();
      }
      await settings.addTodayMinutes(5);

      expect(settings.isTimeUp, isFalse);
      expect(settings.remainingSeconds, 5 * 60);

      now = DateTime(2026, 11, 8, 9);
      await settings.load();
      expect(settings.dailyLimitSeconds, 15 * 60);
      expect(settings.remainingSeconds, 15 * 60);
    });

    test('a new day gives the full time again', () async {
      final settings = await loaded();
      await settings.addPlayedSecond();
      await settings.addPlayedSecond();

      now = DateTime(2026, 11, 8, 0, 0, 1);
      await settings.addPlayedSecond();

      expect(settings.usedSeconds, 1);
    });

    test('the time is kept when the app opens again', () async {
      final first = await loaded();
      await first.addPlayedSecond();
      await first.addTodayMinutes(10);

      final again = await loaded();
      expect(again.usedSeconds, 1);
      expect(again.dailyLimitSeconds, 25 * 60);
    });

    test('the parent can add up to 15 minutes a day in all', () async {
      final settings = await loaded();
      expect(settings.addableMinutes, 15);

      await settings.addTodayMinutes(10);
      expect(settings.dailyLimitSeconds, 25 * 60);
      expect(settings.addableMinutes, 5);

      expect(() => settings.addTodayMinutes(6), throwsArgumentError);
      await settings.addTodayMinutes(5);
      expect(settings.dailyLimitSeconds, 30 * 60);
      expect(settings.addableMinutes, 0);
      expect(() => settings.addTodayMinutes(1), throwsArgumentError);

      // The next day the parent can add 15 minutes again.
      now = now.add(const Duration(days: 1));
      final reopened = await loaded();
      expect(reopened.addableMinutes, 15);
      expect(reopened.dailyLimitSeconds, 15 * 60);
    });

    test('adding less than a minute is refused', () async {
      final settings = await loaded();
      expect(() => settings.addTodayMinutes(0), throwsArgumentError);
    });
  });

  group('the weekly game', () {
    test('stays the same until Friday', () async {
      final settings = await loaded();
      await settings.chooseNextWeekGame(GameKind.oddOneOut);

      now = DateTime(2026, 11, 13, 23, 59); // Friday
      await settings.load();
      expect(settings.weeklyGame, GameKind.memory);
    });

    test('on Saturday it becomes the game the parent chose', () async {
      final settings = await loaded();
      await settings.chooseNextWeekGame(GameKind.oddOneOut);

      now = DateTime(2026, 11, 14, 8);
      await settings.load();

      expect(settings.weeklyGame, GameKind.oddOneOut);
      expect(settings.nextWeekGame, isNull);
    });

    test('if the parent forgot, the next game in order is used', () async {
      final settings = await loaded();

      now = DateTime(2026, 11, 14, 8);
      await settings.load();
      expect(settings.weeklyGame, GameKind.puzzle);

      now = DateTime(2026, 11, 21, 8);
      await settings.load();
      expect(settings.weeklyGame, GameKind.oddOneOut);

      now = DateTime(2026, 11, 28, 8);
      await settings.load();
      expect(settings.weeklyGame, GameKind.circuit);

      now = DateTime(2026, 12, 5, 8);
      await settings.load();
      expect(settings.weeklyGame, GameKind.colorCode);

      // After the last game it goes back to the first one.
      now = DateTime(2026, 12, 12, 8);
      await settings.load();
      expect(settings.weeklyGame, GameKind.memory);
    });

    test('says which game comes automatically', () async {
      final settings = await loaded();
      expect(settings.automaticNextWeekGame, GameKind.puzzle);
    });

    test('the new week starts even while the app stays open', () async {
      final settings = await loaded();

      now = DateTime(2026, 11, 14, 8);
      await settings.addPlayedSecond();

      expect(settings.weeklyGame, GameKind.puzzle);
    });
  });

  group('the extra game', () {
    test('is open with the weekly game until the end of the week', () async {
      final settings = await loaded();
      await settings.setExtraGame(GameKind.puzzle);

      expect(settings.openGames, [GameKind.memory, GameKind.puzzle]);
      expect(settings.isOpen(GameKind.puzzle), isTrue);

      now = DateTime(2026, 11, 13, 20);
      await settings.load();
      expect(settings.extraGame, GameKind.puzzle);

      now = DateTime(2026, 11, 14, 8);
      await settings.load();
      expect(settings.extraGame, isNull);
    });

    test('can be closed', () async {
      final settings = await loaded();
      await settings.setExtraGame(GameKind.puzzle);
      await settings.setExtraGame(null);

      expect(settings.openGames, [GameKind.memory]);
    });

    test('cannot be the weekly game', () async {
      final settings = await loaded();
      expect(() => settings.setExtraGame(GameKind.memory), throwsArgumentError);
    });
  });

  group('levels', () {
    test('the parent moves a level up and down, and it is saved', () async {
      final settings = await loaded();
      await settings.setLevel(GameKind.memory, 2);
      await settings.setLevel(GameKind.memory, 1);

      final again = await loaded();
      expect(again.levelOf(GameKind.memory), 1);
    });

    test('a level out of range is refused', () async {
      final settings = await loaded();
      expect(() => settings.setLevel(GameKind.memory, 3), throwsRangeError);
      expect(() => settings.setLevel(GameKind.memory, -1), throwsRangeError);
    });
  });

  test('the plan survives a trip through JSON', () {
    final plan = GamesPlan(
      weekKey: '2026-11-07',
      weeklyGame: GameKind.puzzle,
      nextWeekGame: GameKind.memory,
      extraGame: GameKind.oddOneOut,
      levels: const {GameKind.puzzle: 2, GameKind.oddOneOut: 1},
      dayKey: '2026-11-09',
      usedSeconds: 120,
      bonusSeconds: 300,
    );

    final copy = GamesPlan.fromJson(plan.toJson());

    expect(copy.toJson(), plan.toJson());
  });

  test('a broken saved plan is refused', () {
    expect(
      () => GamesPlan.fromJson({'weeklyGame': 'chess'}),
      throwsFormatException,
    );
  });
}
