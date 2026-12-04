import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/games/data/games_plan_storage.dart';
import 'package:grad_project/features/games/games_texts.dart';
import 'package:grad_project/features/games/logic/games_settings.dart';
import 'package:grad_project/features/games/models/game_kind.dart';
import 'package:grad_project/features/games/models/game_level.dart';
import 'package:grad_project/features/games/screens/levels_screen.dart';

void main() {
  late GamesSettings settings;
  int? played;

  setUp(() {
    settings = GamesSettings(
      InMemoryGamesPlanStorage(),
      now: () => DateTime(2026, 11, 7, 10),
    );
    played = null;
  });

  Future<void> pumpLevels(
    WidgetTester tester, {
    GameKind game = GameKind.memory,
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: LevelsScreen(
          game: game,
          settings: settings,
          onPlay: (i) => played = i,
        ),
      ),
    );
  }

  testWidgets('shows the three levels with their cards and time', (
    tester,
  ) async {
    await pumpLevels(tester);

    for (var i = 0; i < GameLevel.all.length; i++) {
      final level = GameLevel.all[i];
      expect(find.text(GamesTexts.levelTitle(i)), findsOneWidget);
      expect(
        find.text(
          '${GamesTexts.cardsCount(level.cardCount)}'
          '${GamesTexts.summarySeparator}',
        ),
        findsOneWidget,
      );
      expect(find.text(formatTime(level.seconds)), findsOneWidget);
    }
  });

  testWidgets('the puzzle levels show pieces and time', (tester) async {
    await pumpLevels(tester, game: GameKind.puzzle);

    expect(find.text(GamesTexts.puzzleTitle), findsOneWidget);
    expect(
      find.text('${GamesTexts.piecesCount(4)}${GamesTexts.summarySeparator}'),
      findsOneWidget,
    );
    expect(find.text('2:00'), findsOneWidget);
  });

  testWidgets('the odd one out levels show rounds and time', (tester) async {
    await pumpLevels(tester, game: GameKind.oddOneOut);

    for (final rounds in [3, 4, 5]) {
      expect(
        find.text(
          '${GamesTexts.roundsCount(rounds)}${GamesTexts.summarySeparator}',
        ),
        findsOneWidget,
      );
    }
    expect(find.text('1:30'), findsOneWidget);
    expect(find.text('2:00'), findsOneWidget);
    expect(find.text('3:00'), findsOneWidget);
  });

  testWidgets('the weekly game shows its child level', (tester) async {
    // A fresh plan starts with the memory game as this week's game.
    await pumpLevels(tester);

    expect(find.text(GamesTexts.chosenForChild), findsOneWidget);
    expect(find.text(GamesTexts.chooseForChild), findsNWidgets(2));
  });

  testWidgets('a game not open this week has no child level buttons', (
    tester,
  ) async {
    await pumpLevels(tester, game: GameKind.puzzle);

    expect(find.text(GamesTexts.chosenForChild), findsNothing);
    expect(find.text(GamesTexts.chooseForChild), findsNothing);
  });

  testWidgets('the parent can move the child level up and down', (
    tester,
  ) async {
    await pumpLevels(tester);

    // The first button that says "choose" belongs to the second level.
    await tester.tap(find.text(GamesTexts.chooseForChild).first);
    await tester.pumpAndSettle();
    expect(settings.levelOf(GameKind.memory), 1);

    await tester.tap(find.text(GamesTexts.chooseForChild).first);
    await tester.pumpAndSettle();
    expect(settings.levelOf(GameKind.memory), 0);
    expect(settings.weeklyGame, GameKind.memory);
  });

  testWidgets('the extra game has child level buttons too', (tester) async {
    await settings.setExtraGame(GameKind.puzzle);
    await pumpLevels(tester, game: GameKind.puzzle);

    await tester.tap(find.text(GamesTexts.chooseForChild).last);
    await tester.pumpAndSettle();

    expect(settings.levelOf(GameKind.puzzle), 2);
  });

  testWidgets('tapping a level asks to play it', (tester) async {
    await pumpLevels(tester);

    await tester.tap(find.text(GamesTexts.levelTitle(2)));
    await tester.pump();

    expect(played, 2);
  });
}
