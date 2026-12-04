import 'package:flutter/material.dart';

import '../games_colors.dart';
import '../games_styles.dart';
import '../games_texts.dart';
import '../logic/games_settings.dart';
import '../models/game_kind.dart';
import '../models/game_level.dart';
import 'game_button.dart';
import 'games_panel.dart';
import 'thick_box.dart';

/// The parent's controls on the games list page: this week's game and its
/// level, an extra game, today's play time, and next week's game.
class ParentPlanPanel extends StatelessWidget {
  const ParentPlanPanel({super.key, required this.settings});

  final GamesSettings settings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final weekly = settings.weeklyGame;
        final extra = settings.extraGame;
        final next = settings.nextWeekGame;
        return GamesPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(GamesTexts.planTitle, style: GamesStyles.display(size: 21)),
              const SizedBox(height: 10),

              // This week's game: fixed, only the level changes.
              const _Label(GamesTexts.weeklyGameLabel),
              _GameName(weekly.title),
              _LevelChips(
                game: weekly,
                level: settings.levelOf(weekly),
                onChanged: (level) => settings.setLevel(weekly, level),
              ),
              const _Note(GamesTexts.weeklyGameNote),
              const _Divider(),

              // The extra game for the rest of the week.
              const _Label(GamesTexts.extraGameLabel),
              if (extra == null) ...[
                const _Note(GamesTexts.extraGameNote),
                _Chips(
                  children: [
                    for (final game in GameKind.values)
                      if (game != weekly)
                        _Chip(
                          text: game.title,
                          selected: false,
                          onTap: () => settings.setExtraGame(game),
                        ),
                  ],
                ),
              ] else ...[
                _GameName(extra.title),
                _LevelChips(
                  game: extra,
                  level: settings.levelOf(extra),
                  onChanged: (level) => settings.setLevel(extra, level),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: GameButton(
                    GamesTexts.closeExtraGame,
                    onTap: () => settings.setExtraGame(null),
                  ),
                ),
              ],
              const _Divider(),

              // Today's play time.
              const _Label(GamesTexts.todayTimeLabel),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      GamesTexts.todayTimeSummary(
                        formatTime(settings.remainingSeconds),
                        formatTime(settings.dailyLimitSeconds),
                      ),
                      style: GamesStyles.body(
                        size: 16,
                        weight: FontWeight.w500,
                        color: GamesColors.ink,
                      ),
                    ),
                  ),
                  GameButton(
                    GamesTexts.addFiveMinutes,
                    primary: true,
                    onTap: () => settings.addTodayMinutes(5),
                  ),
                ],
              ),
              const _Note(GamesTexts.addTimeNote),
              const _Divider(),

              // Next week's game.
              const _Label(GamesTexts.nextWeekGameLabel),
              _Chips(
                children: [
                  for (final game in GameKind.values)
                    _Chip(
                      text: game.title,
                      selected: game == next,
                      onTap: () => settings.chooseNextWeekGame(game),
                    ),
                ],
              ),
              if (next == null)
                _Note(
                  GamesTexts.nextWeekAutomatic(
                    settings.automaticNextWeekGame.title,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: GamesStyles.body(
      size: 15.2,
      weight: FontWeight.w600,
      color: GamesColors.inkSoft,
    ),
  );
}

class _GameName extends StatelessWidget {
  const _GameName(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: GamesStyles.display(size: 20, color: GamesColors.text),
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6, bottom: 6),
    child: Text(
      text,
      style: GamesStyles.body(size: 13.6, color: GamesColors.inkSoft),
    ),
  );
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 8),
    child: Divider(height: 1, thickness: 2, color: GamesColors.line),
  );
}

class _LevelChips extends StatelessWidget {
  const _LevelChips({
    required this.game,
    required this.level,
    required this.onChanged,
  });

  final GameKind game;
  final int level;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return _Chips(
      children: [
        for (var i = 0; i < game.levelCount; i++)
          _Chip(
            text: GamesTexts.levelTitle(i),
            semanticLabel: '${game.title} ${GamesTexts.levelChipLabel(i)}',
            selected: i == level,
            onTap: () => onChanged(i),
          ),
      ],
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 8, runSpacing: 8, children: children);
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.text,
    required this.selected,
    required this.onTap,
    this.semanticLabel,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel ?? text,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: ThickBox(
          fill: selected ? GamesColors.text : Colors.white,
          border: selected ? GamesColors.text : GamesColors.edge,
          radius: BorderRadius.circular(999),
          bottom: 3,
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                const Icon(Icons.check_rounded, size: 18, color: Colors.white),
                const SizedBox(width: 4),
              ],
              Text(
                text,
                style: GamesStyles.body(
                  size: 14.7,
                  weight: FontWeight.w500,
                  color: selected ? Colors.white : GamesColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
