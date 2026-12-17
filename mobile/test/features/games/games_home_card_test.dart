import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/games/data/games_plan_storage.dart';
import 'package:grad_project/features/games/games_texts.dart';
import 'package:grad_project/features/games/logic/games_settings.dart';
import 'package:grad_project/features/games/models/game_kind.dart';
import 'package:grad_project/features/games/models/games_plan.dart';
import 'package:grad_project/features/games/widgets/games_home_card.dart';

// 2026-11-07 is a Saturday.
final DateTime _today = DateTime(2026, 11, 7, 10);

void main() {
  Future<GamesSettings> pumpCard(
    WidgetTester tester,
    GamesPlan plan, {
    VoidCallback? onTap,
  }) async {
    final settings = GamesSettings(
      InMemoryGamesPlanStorage(plan),
      now: () => _today,
    );
    await settings.load();
    addTearDown(settings.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: GamesHomeCard(settings: settings, onTap: onTap),
          ),
        ),
      ),
    );
    return settings;
  }

  testWidgets('shows this week\'s games and reminds about next week', (
    tester,
  ) async {
    await pumpCard(
      tester,
      const GamesPlan(
        weekKey: '2026-11-07',
        weeklyGame: GameKind.memory,
        extraGame: GameKind.colorCode,
        dayKey: '2026-11-07',
      ),
    );

    expect(find.textContaining(GamesTexts.memoryCardsTitle), findsOneWidget);
    expect(find.textContaining(GamesTexts.colorCodeTitle), findsOneWidget);
    expect(find.text(GamesTexts.homeReminderTitle), findsOneWidget);
    // Puzzle comes after memory, so it is the automatic next game.
    expect(
      find.text(GamesTexts.nextWeekAutomatic(GameKind.puzzle.title)),
      findsOneWidget,
    );
  });

  testWidgets('no reminder once next week\'s game is chosen', (tester) async {
    final settings = await pumpCard(
      tester,
      const GamesPlan(
        weekKey: '2026-11-07',
        weeklyGame: GameKind.memory,
        dayKey: '2026-11-07',
      ),
    );

    await settings.chooseNextWeekGame(GameKind.circuit);
    await tester.pump();

    expect(find.text(GamesTexts.homeReminderTitle), findsNothing);
    expect(
      find.text(GamesTexts.homeNextWeekGame(GameKind.circuit.title)),
      findsOneWidget,
    );
  });

  testWidgets('tapping the card opens the games', (tester) async {
    var opened = 0;
    await pumpCard(
      tester,
      const GamesPlan(
        weekKey: '2026-11-07',
        weeklyGame: GameKind.memory,
        dayKey: '2026-11-07',
      ),
      onTap: () => opened++,
    );

    await tester.tap(find.text(GamesTexts.homeCardTitle));
    expect(opened, 1);
  });
}
