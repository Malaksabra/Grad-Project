import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'package:flutter/services.dart';

import '../../../shared/widgets/parent_card.dart';
import '../games_colors.dart';
import '../games_styles.dart';
import '../games_texts.dart';
import '../logic/games_settings.dart';
import '../models/game_kind.dart';
import '../models/game_level.dart';
import 'game_button.dart';
import 'thick_box.dart';

/// The parts of the plan, one line each.
enum _PlanPart { weeklyGame, extraGame, todayTime, nextWeek }

/// The parent's controls on the games list page: this week's game and its
/// level, an extra game, today's play time, and next week's game.
///
/// Each part is one line with what is chosen now. Tapping a line opens its
/// choices and closes the others, so the page never shows too much at once.
class ParentPlanPanel extends StatefulWidget {
  const ParentPlanPanel({super.key, required this.settings});

  final GamesSettings settings;

  @override
  State<ParentPlanPanel> createState() => _ParentPlanPanelState();
}

class _ParentPlanPanelState extends State<ParentPlanPanel> {
  _PlanPart? _open;

  void _toggle(_PlanPart part) =>
      setState(() => _open = _open == part ? null : part);

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final weekly = settings.weeklyGame;
        final extra = settings.extraGame;
        final next = settings.nextWeekGame;
        String withLevel(GameKind game) =>
            '${game.title}، ${GamesTexts.levelTitle(settings.levelOf(game))}';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(GamesTexts.planTitle, style: GamesStyles.display(size: 21)),
            const SizedBox(height: 10),
            ParentCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  // This week's game: fixed, only the level changes.
                  _PlanRow(
                    icon: Icons.star_outline_rounded,
                    title: GamesTexts.weeklyGameLabel,
                    value: withLevel(weekly),
                    isOpen: _open == _PlanPart.weeklyGame,
                    onTap: () => _toggle(_PlanPart.weeklyGame),
                    children: [
                      _LevelChips(
                        game: weekly,
                        level: settings.levelOf(weekly),
                        onChanged: (level) => settings.setLevel(weekly, level),
                      ),
                      const _Note(GamesTexts.weeklyGameNote),
                    ],
                  ),
                  const Divider(height: 1),

                  // The extra game for the rest of the week.
                  _PlanRow(
                    icon: Icons.add_circle_outline_rounded,
                    title: GamesTexts.extraGameLabel,
                    value: extra == null
                        ? GamesTexts.noExtraGame
                        : withLevel(extra),
                    isOpen: _open == _PlanPart.extraGame,
                    onTap: () => _toggle(_PlanPart.extraGame),
                    children: [
                      if (extra == null) ...[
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
                        const _Note(GamesTexts.extraGameNote),
                      ] else ...[
                        _LevelChips(
                          game: extra,
                          level: settings.levelOf(extra),
                          onChanged: (level) => settings.setLevel(extra, level),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () => settings.setExtraGame(null),
                          child: const Text(GamesTexts.closeExtraGame),
                        ),
                      ],
                    ],
                  ),
                  const Divider(height: 1),

                  // Today's play time.
                  _PlanRow(
                    icon: Icons.timer_outlined,
                    title: GamesTexts.todayTimeLabel,
                    value: GamesTexts.todayTimeSummary(
                      formatTime(settings.remainingSeconds),
                      formatTime(settings.dailyLimitSeconds),
                    ),
                    isOpen: _open == _PlanPart.todayTime,
                    onTap: () => _toggle(_PlanPart.todayTime),
                    children: [
                      _AddMinutes(settings: settings),
                      const _Note(GamesTexts.addTimeNote),
                    ],
                  ),
                  const Divider(height: 1),

                  // Next week's game.
                  _PlanRow(
                    icon: Icons.event_outlined,
                    title: GamesTexts.nextWeekGameLabel,
                    value: next?.title ?? GamesTexts.nextWeekNotChosen,
                    isOpen: _open == _PlanPart.nextWeek,
                    onTap: () => _toggle(_PlanPart.nextWeek),
                    children: [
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
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// One line of the plan: an icon, a title, and what is chosen now. Its
/// choices show under it while it is open.
class _PlanRow extends StatelessWidget {
  const _PlanRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.isOpen,
    required this.onTap,
    required this.children,
  });

  final IconData icon;
  final String title;
  final String value;
  final bool isOpen;
  final VoidCallback onTap;
  final List<Widget> children;

  static const Duration _duration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: isOpen,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  SoftIconBox(
                    size: 44,
                    child: Icon(icon, size: 24, color: AppColors.primary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: GamesStyles.body(
                            size: 16.5,
                            weight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                        ),
                        Text(
                          value,
                          style: GamesStyles.body(
                            size: 14.5,
                            color: AppColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: isOpen ? 0.5 : 0,
                    duration: _duration,
                    child: const Icon(
                      Icons.expand_more_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (isOpen)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
      ],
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
            text: GamesTexts.levelNames[i],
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
