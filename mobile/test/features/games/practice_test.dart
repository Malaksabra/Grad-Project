import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/core/feedback/reaction_overlay.dart';
import 'package:grad_project/features/games/data/games_plan_storage.dart';
import 'package:grad_project/features/games/data/practice_storage.dart';
import 'package:grad_project/features/games/games_images.dart';
import 'package:grad_project/features/games/games_texts.dart';
import 'package:grad_project/features/games/models/game_kind.dart';
import 'package:grad_project/features/games/models/games_plan.dart';
import 'package:grad_project/features/games/models/puzzle_level.dart';
import 'package:grad_project/features/games/practice/circuit_practice.dart';
import 'package:grad_project/features/games/practice/color_code_practice.dart';
import 'package:grad_project/features/games/practice/game_with_practice.dart';
import 'package:grad_project/features/games/practice/memory_practice.dart';
import 'package:grad_project/features/games/practice/odd_one_out_practice.dart';
import 'package:grad_project/features/games/practice/practice.dart';
import 'package:grad_project/features/games/practice/practice_page.dart';
import 'package:grad_project/features/games/practice/puzzle_practice.dart';
import 'package:grad_project/features/games/screens/child_game_screen.dart';
import 'package:grad_project/features/games/screens/memory_game_screen.dart';
import 'package:grad_project/features/games/widgets/game_icon.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Key _hand = ValueKey('practice_hand');

class _MemoryPracticeStorage implements PracticeStorage {
  final Set<String> seen = {};

  @override
  Future<bool> wasSeen(GamePlayer player, String game) async =>
      seen.contains('${player.name} $game');

  @override
  Future<void> markSeen(GamePlayer player, String game) async =>
      seen.add('${player.name} $game');
}

/// Longer than any demo: the longest is the color code one.
Future<void> _watchDemo(WidgetTester tester) async {
  for (var i = 0; i < 60; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

void _useScreen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

bool _isTrying() =>
    find.bySemanticsLabel(RegExp(GamesTexts.practiceTry)).evaluate().isNotEmpty;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Practice practiceOf(GameKind game) => switch (game) {
    GameKind.memory => MemoryPractice(),
    GameKind.puzzle => PuzzlePractice(),
    GameKind.oddOneOut => OddOneOutPractice(),
    GameKind.circuit => CircuitPractice(),
    GameKind.colorCode => ColorCodePractice(),
  };

  group('each practice', () {
    for (final game in GameKind.values) {
      testWidgets('${game.name}: following the hand finishes it', (
        tester,
      ) async {
        final practice = practiceOf(game);
        addTearDown(practice.dispose);
        practice.startDemo();
        for (final step in practice.demo) {
          if (step.taps) practice.tap(step.spot);
          await tester.pump(step.pause);
        }

        practice.startTry();
        expect(practice.isDone, isFalse);
        for (var i = 0; i < 40 && !practice.isDone; i++) {
          final hint = practice.hint;
          if (hint != null) practice.tap(hint);
          await tester.pump(const Duration(milliseconds: 500));
        }
        expect(practice.isDone, isTrue);
        expect(practice.hint, isNull);
      });
    }
  });

  testWidgets('memory: two different cards turn back', (tester) async {
    final practice = MemoryPractice()..startTry();
    addTearDown(practice.dispose);
    practice.tap('0');
    practice.tap('1');
    expect(practice.cards.where((c) => c.isFaceUp), hasLength(2));
    await tester.pump(const Duration(seconds: 2));
    expect(practice.cards.where((c) => c.isFaceUp), isEmpty);
    expect(practice.isDone, isFalse);
  });

  test('puzzle: any swap finishes, even a wrong one', () {
    final practice = PuzzlePractice()..startTry();
    addTearDown(practice.dispose);
    practice.tap('2');
    practice.tap('3');
    expect(practice.isDone, isTrue);
  });

  test('odd one out: a wrong picture only fades', () {
    final practice = OddOneOutPractice()..startTry();
    addTearDown(practice.dispose);
    practice.tap('1');
    expect(practice.items[1].isWrongPick, isTrue);
    expect(practice.isDone, isFalse);
    expect(practice.hint, '0');
  });

  testWidgets('color code: the hand\'s guess shows the three hints', (
    tester,
  ) async {
    final practice = ColorCodePractice()..startDemo();
    addTearDown(practice.dispose);
    for (final step in practice.demo) {
      practice.tap(step.spot);
      await tester.pump(step.pause);
    }
    expect(practice.guesses.single.hints.toSet(), hasLength(3));
    // The color that is right and the one from another place were uncovered.
    expect(practice.revealed, {0, 2});
  });

  testWidgets('color code: a wrong guess also finishes', (tester) async {
    final practice = ColorCodePractice()..startTry();
    addTearDown(practice.dispose);
    for (final spot in ['color_1', 'color_1', 'color_1', 'confirm']) {
      practice.tap(spot);
    }
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(practice.isDone, isTrue);
  });

  group('the page', () {
    for (final game in GameKind.values) {
      testWidgets('${game.name}: shows, then waits for the child, on a small '
          'phone with big text', (tester) async {
        _useScreen(tester, const Size(330, 620));
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.3)),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: child!,
              ),
            ),
            home: PracticePage(game: game, onPlay: () {}),
          ),
        );
        expect(_isTrying(), isFalse);
        await _watchDemo(tester);
        expect(_isTrying(), isTrue);
        expect(find.byKey(_hand), findsOneWidget);
        // The hand is inside the screen.
        final hand = tester.getRect(find.byKey(_hand));
        expect(hand.topLeft.dx, greaterThan(0));
        expect(hand.topLeft.dx, lessThan(330));
        expect(find.byKey(const ValueKey('reaction_balloons')), findsNothing);
      });
    }

    testWidgets('tapping during the demo starts the child\'s turn', (
      tester,
    ) async {
      _useScreen(tester, const Size(400, 800));
      await tester.pumpWidget(
        MaterialApp(
          home: PracticePage(game: GameKind.memory, onPlay: () {}),
        ),
      );
      await tester.pump(const Duration(milliseconds: 800));
      await tester.tap(find.byKey(const ValueKey('practice_card_0')));
      await tester.pump();
      expect(_isTrying(), isTrue);
    });

    testWidgets('finishing is praised, and a miss is never told "try again"', (
      tester,
    ) async {
      _useScreen(tester, const Size(400, 800));
      await tester.pumpWidget(
        MaterialApp(
          home: PracticePage(game: GameKind.oddOneOut, onPlay: () {}),
        ),
      );
      await _watchDemo(tester);
      await tester.tap(find.byKey(const ValueKey('practice_item_1')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(ReactionTexts.tryAgain), findsNothing);
      await tester.tap(find.byKey(const ValueKey('practice_item_0')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('reaction_balloons')), findsOneWidget);
    });
  });

  group('before the real game', () {
    testWidgets('nothing is reported, then the game opens', (tester) async {
      _useScreen(tester, const Size(400, 800));
      var reports = 0;
      var starts = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: GameWithPractice(
            game: GameKind.memory,
            levelIndex: 0,
            player: GamePlayer.child,
            onGameStart: () => starts++,
            onFinished: (_) => reports++,
            onProgress: (_) => reports++,
          ),
        ),
      );
      await _watchDemo(tester);
      await tester.tap(find.byKey(const ValueKey('practice_card_0')));
      await tester.tap(find.byKey(const ValueKey('practice_card_2')));
      await tester.pump(const Duration(seconds: 2));
      expect(reports, 0);
      expect(starts, 0);

      await tester.tap(find.text(GamesTexts.practicePlay));
      await tester.pump();
      expect(starts, 1);
      expect(find.byType(MemoryGameScreen), findsOneWidget);
      expect(find.text('2:00'), findsOneWidget);
    });

    testWidgets('it does not use the child\'s play time', (tester) async {
      _useScreen(tester, const Size(800, 1600));
      final storage = InMemoryGamesPlanStorage(
        const GamesPlan(
          weekKey: '2026-11-07',
          weeklyGame: GameKind.memory,
          dayKey: '2026-11-07',
          usedSeconds: 60,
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
      await tester.tap(find.text(GamesTexts.memoryCardsTitle));
      await _watchDemo(tester);
      expect(find.text('14:00'), findsWidgets);

      await tester.tap(find.text(GamesTexts.practicePlay));
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      expect(storage.saved!.usedSeconds, 63);
    });
  });

  group('only the first time', () {
    Widget game(PracticeStorage storage, GamePlayer player) => MaterialApp(
      home: GameWithPractice(
        key: UniqueKey(),
        game: GameKind.memory,
        levelIndex: 0,
        player: player,
        storage: storage,
      ),
    );

    testWidgets('it shows once for the child, even if a parent saw it', (
      tester,
    ) async {
      _useScreen(tester, const Size(400, 800));
      final storage = _MemoryPracticeStorage();

      await tester.pumpWidget(game(storage, GamePlayer.parent));
      await tester.pump();
      await tester.tap(find.text(GamesTexts.practicePlay));
      await tester.pump();

      await tester.pumpWidget(game(storage, GamePlayer.child));
      await tester.pump();
      expect(find.byType(PracticePage), findsOneWidget);
      await tester.tap(find.text(GamesTexts.practicePlay));
      await tester.pump();

      await tester.pumpWidget(game(storage, GamePlayer.child));
      await tester.pump();
      expect(find.byType(PracticePage), findsNothing);
      expect(find.byType(MemoryGameScreen), findsOneWidget);
    });

    testWidgets('leaving before "play" shows it again', (tester) async {
      _useScreen(tester, const Size(400, 800));
      final storage = _MemoryPracticeStorage();
      for (var i = 0; i < 2; i++) {
        await tester.pumpWidget(game(storage, GamePlayer.child));
        await tester.pump();
        expect(find.byType(PracticePage), findsOneWidget);
      }
    });

    testWidgets('the help button opens it, and both clocks wait, even '
        'when the app goes to the background meanwhile', (tester) async {
      SharedPreferences.setMockInitialValues({
        'game_practice_seen_v1_child_memory': true,
      });
      _useScreen(tester, const Size(800, 1600));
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
      await tester.tap(find.text(GamesTexts.memoryCardsTitle));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byKey(const ValueKey('card_0')));
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('1:57'), findsOneWidget);
      final used = storage.saved!.usedSeconds;

      await tester.tap(find.byKey(const ValueKey('practice_help')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(PracticePage), findsOneWidget);
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await _watchDemo(tester);
      expect(storage.saved!.usedSeconds, used);

      await tester.tap(find.text(GamesTexts.practicePlay));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.byType(PracticePage), findsNothing);
      // The same round goes on from the same second.
      expect(find.text('1:57'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('1:55'), findsOneWidget);
      expect(storage.saved!.usedSeconds, used + 2);
    });
  });

  group('the help button', () {
    const help = ValueKey('practice_help');

    Widget app(
      GameKind game, {
      PracticeStorage? storage,
      bool reduceMotion = false,
    }) => MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: child!,
      ),
      home: GameWithPractice(
        game: game,
        levelIndex: 0,
        player: GamePlayer.child,
        storage: storage ?? _MemoryPracticeStorage(),
      ),
    );

    for (final game in GameKind.values) {
      testWidgets('${game.name}: shows its game, without words', (
        tester,
      ) async {
        _useScreen(tester, const Size(400, 800));
        final storage = _MemoryPracticeStorage()
          ..seen.add('child ${game.name}');
        await tester.pumpWidget(app(game, storage: storage));
        await tester.pump();
        final button = find.byKey(help);
        expect(
          find.descendant(of: button, matching: find.byType(Text)),
          findsNothing,
        );
        final picture = tester.widget<GameIcon>(
          find.descendant(of: button, matching: find.byType(GameIcon)),
        );
        expect(picture.path, game.image);
        expect(tester.getSize(button).shortestSide, greaterThanOrEqualTo(48));
        expect(find.bySemanticsLabel(GamesTexts.practiceHelp), findsOneWidget);
      });
    }

    testWidgets('the practice shrinks into it, over a game that already '
        'answers', (tester) async {
      _useScreen(tester, const Size(400, 800));
      await tester.pumpWidget(app(GameKind.memory));
      await tester.pump();
      await tester.tap(find.text(GamesTexts.practicePlay));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(PracticePage), findsOneWidget);
      final button = tester.getRect(find.byKey(help));
      final page = tester.getRect(find.byType(PracticePage));
      expect((page.center - button.center).distance, lessThan(20));

      await tester.tap(find.byKey(const ValueKey('card_0')));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      expect(find.byType(PracticePage), findsNothing);
    });

    testWidgets('leaving while it shrinks is safe', (tester) async {
      _useScreen(tester, const Size(400, 800));
      await tester.pumpWidget(app(GameKind.puzzle));
      await tester.pump();
      await tester.tap(find.text(GamesTexts.practicePlay));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    });

    testWidgets('with reduced motion nothing shrinks', (tester) async {
      _useScreen(tester, const Size(400, 800));
      await tester.pumpWidget(app(GameKind.memory, reduceMotion: true));
      await tester.pump();
      await tester.tap(find.text(GamesTexts.practicePlay));
      await tester.pump();
      expect(find.byType(PracticePage), findsNothing);
      expect(find.byKey(help), findsOneWidget);
    });
  });

  test('every puzzle level has pictures of its own', () {
    expect(GamesImages.puzzles, hasLength(PuzzleLevel.all.length));
    final all = [for (final level in GamesImages.puzzles) ...level];
    expect(all.toSet(), hasLength(all.length));
  });
}
