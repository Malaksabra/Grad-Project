import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'package:flutter/services.dart';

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
              Text(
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
              const SizedBox(height: 8),
              _AddMinutes(settings: settings),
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

/// A box where the parent types how many minutes to add for today, up to
/// [GamesSettings.addableMinutes], and a "زوّد" button.
class _AddMinutes extends StatefulWidget {
  const _AddMinutes({required this.settings});

  final GamesSettings settings;

  @override
  State<_AddMinutes> createState() => _AddMinutesState();
}

class _AddMinutesState extends State<_AddMinutes> {
  final TextEditingController _text = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _add() {
    final left = widget.settings.addableMinutes;
    final minutes = int.tryParse(_text.text.trim());
    if (minutes == null || minutes < 1 || minutes > left) {
      setState(() => _error = GamesTexts.addMinutesError(left));
      return;
    }
    widget.settings.addTodayMinutes(minutes);
    _text.clear();
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.settings.addableMinutes;
    final canAdd = left > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('add_minutes_field'),
                controller: _text,
                enabled: canAdd,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(2),
                ],
                textAlign: TextAlign.center,
                style: GamesStyles.display(size: 20, color: GamesColors.text),
                onSubmitted: (_) => _add(),
                decoration: InputDecoration(
                  hintText: GamesTexts.addMinutesHint,
                  hintStyle: GamesStyles.body(
                    size: 15,
                    color: GamesColors.inkSoft,
                  ),
                  isDense: true,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: const BorderSide(
                      color: GamesColors.edge,
                      width: 2,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: const BorderSide(
                      color: GamesColors.edge,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            GameButton(
              GamesTexts.addMinutes,
              primary: true,
              onTap: canAdd ? _add : null,
            ),
          ],
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              _error!,
              style: GamesStyles.body(
                size: 13.6,
                weight: FontWeight.w600,
                color: AppColors.alert,
              ),
            ),
          ),
        _Note(GamesTexts.addMinutesNote(left)),
      ],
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
    child: Divider(height: 1, color: GamesColors.line),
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
          fill: selected ? AppColors.primary : Colors.white,
          border: selected ? AppColors.primary : AppColors.primaryRing,
          radius: BorderRadius.circular(999),
          top: 1.5,
          side: 1.5,
          bottom: 1.5,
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
