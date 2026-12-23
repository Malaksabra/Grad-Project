import 'dart:async';

import 'package:flutter/material.dart';
import 'package:grad_project/core/stars/stars_manager.dart';

import '../../../core/theme/app_colors.dart';
import '../data/game_results_storage.dart';
import '../data/games_plan_storage.dart';
import '../data/practice_storage.dart';
import '../games_colors.dart';
import '../games_styles.dart';
import '../games_texts.dart';
import '../logic/day_key.dart';
import '../logic/games_settings.dart';
import '../models/game_kind.dart';
import '../practice/game_with_practice.dart';
import '../widgets/child_done_view.dart';
import '../widgets/clock_pauses_in_background.dart';
import '../widgets/games_image.dart';
import '../widgets/games_page.dart';
import '../widgets/guide_row.dart';
import '../widgets/thick_box.dart';
import '../widgets/time_label.dart';

/// What the child sees when opening the games: this week's game, and the
/// extra game if the parent opened one, each at the level the parent set.
///
/// The child can play and replay while today's play time lasts. When it is
/// over, even in the middle of a level, the game closes and a "done for
/// today" message shows instead.
class ChildGameScreen extends StatefulWidget {
  const ChildGameScreen({super.key, this.storage, this.now});

  /// Where the parent's plan is saved. Defaults to the phone's storage.
  final GamesPlanStorage? storage;

  /// The current time. For tests only: lets a test choose the day.
  final DateTime Function()? now;

  @override
  State<ChildGameScreen> createState() => _ChildGameScreenState();
}

class _ChildGameScreenState extends State<ChildGameScreen> {
  late final GamesSettings _settings;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _settings = GamesSettings(
      widget.storage ?? SharedPreferencesGamesPlanStorage(),
      now: widget.now,
    );
    _load();
  }

  // The plan is read every time this page opens, so it is the latest one.
  Future<void> _load() async {
    await _settings.load();
    if (!mounted) return;
    setState(() => _isLoaded = true);
  }

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  void _play(GameKind game) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChildPlaySession(settings: _settings, game: game),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded) return const Scaffold();
    return ListenableBuilder(
      listenable: _settings,
      builder: (context, _) {
        if (_settings.isTimeUp) return const ChildDoneView();
        return GamesPage(
          title: GamesTexts.sectionTitle,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const GuideRow(text: GamesTexts.childGuide),
                _TimeLeftBar(seconds: _settings.remainingSeconds),
                const SizedBox(height: 14),
                for (final game in _settings.openGames) ...[
                  _ChildGameCard(
                    game: game,
                    level: _settings.levelOf(game),
                    onTap: () => _play(game),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// One game played by the child. It counts today's play time every second,
/// and closes the game when the time is over.
class ChildPlaySession extends StatefulWidget {
  const ChildPlaySession({
    super.key,
    required this.settings,
    required this.game,
    this.results = const SharedPreferencesGameResultsStorage(),
  });

  final GamesSettings settings;
  final GameKind game;

  /// Where each finished level is recorded for the monthly report.
  final GameResultsStorage results;

  @override
  State<ChildPlaySession> createState() => _ChildPlaySessionState();
}

class _ChildPlaySessionState extends State<ChildPlaySession>
    with ClockPausesInBackground<ChildPlaySession> {
  Timer? _clock;
  late final int _level;

  /// A level left in the middle earlier today.
  late final Map<String, Object?>? _savedProgress;

  @override
  Timer? get clock => _clock;

  @override
  void initState() {
    super.initState();
    // The level stays the same for the whole visit, even if the parent
    // changes it meanwhile.
    _level = widget.settings.levelOf(widget.game);
    _savedProgress = widget.settings.progressOf(widget.game, _level);
  }

  // Today's play time is not counted while the app is in the background.
  @override
  void startClock() {
    if (widget.settings.isTimeUp) return;
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      widget.settings.addPlayedSecond();
      if (widget.settings.isTimeUp) _clock?.cancel();
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  // Every finished level is recorded. A star only for a win: StarsManager
  // gives one star per level a day.
  void _onFinished(bool won) {
    widget.results.add(
      GameResultRecord(
        day: dayKey(DateTime.now()),
        game: widget.game.name,
        level: _level,
        won: won,
      ),
    );
    if (!won) return;
    StarsManager.instance.awardStarForUnit(
      type: StarUnitType.game,
      unitId: '${widget.game.name}_$_level',
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, child) {
        if (widget.settings.isTimeUp) return const ChildDoneView();
        return Scaffold(
          body: Column(
            children: [
              Expanded(
                child: MediaQuery.removePadding(
                  context: context,
                  removeBottom: true,
                  child: child!,
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: _TimeLeftBar(
                    seconds: widget.settings.remainingSeconds,
                  ),
                ),
              ),
            ],
          ),
        );
      },
      // Built once, so the game keeps its state while the time changes.
      child: GameWithPractice(
        game: widget.game,
        levelIndex: _level,
        player: GamePlayer.child,
        // Learning how to play does not use today's time: the clock starts
        // with the real game, and waits while the practice is open again.
        onGameStart: startClock,
        onHelpChanged: pauseForHelp,
        onFinished: _onFinished,
        // A level left in the middle earlier today continues where it was.
        savedProgress: _savedProgress,
        onProgress: (snapshot) =>
            widget.settings.saveProgress(widget.game, _level, snapshot),
      ),
    );
  }
}

/// "وقت اللعب الباقي" with today's remaining time.
class _TimeLeftBar extends StatelessWidget {
  const _TimeLeftBar({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    final style = GamesStyles.display(size: 18, color: GamesColors.text);
    return ThickBox(
      fill: Colors.white,
      border: GamesColors.edge,
      radius: BorderRadius.circular(999),
      bottom: 4,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(GamesTexts.timeLeftLabel, style: style)),
          TimeLabel(seconds: seconds, style: style, iconSize: 24),
        ],
      ),
    );
  }
}

class _ChildGameCard extends StatelessWidget {
  const _ChildGameCard({
    required this.game,
    required this.level,
    required this.onTap,
  });

  final GameKind game;
  final int level;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: game.title,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: ThickBox(
          fill: Colors.white,
          border: GamesColors.edge,
          radius: BorderRadius.circular(30),
          bottom: 6,
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              AspectRatio(
                aspectRatio: 5 / 4,
                child: WholeGamesImage(game.image),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          game.title,
                          style: GamesStyles.display(
                            size: 21,
                            color: GamesColors.text,
                          ),
                        ),
                        Text(
                          GamesTexts.levelTitle(level),
                          style: GamesStyles.body(
                            size: 15.2,
                            color: GamesColors.inkSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.play_circle_fill_rounded,
                    size: 56,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
