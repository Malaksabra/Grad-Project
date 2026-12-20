import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/feedback/reaction_overlay.dart';
import '../games_colors.dart';
import '../games_images.dart';
import '../games_styles.dart';
import '../games_texts.dart';
import '../logic/odd_one_out_game.dart';
import '../models/odd_one_out_level.dart';
import '../widgets/clock_pauses_in_background.dart';
import '../widgets/end_panel.dart';
import '../widgets/filled_grid.dart';
import '../widgets/game_play_layout.dart';
import '../widgets/games_image.dart';
import '../widgets/thick_box.dart';
import '../widgets/time_label.dart';

/// The "pick the different one" page. The rules live in [OddOneOutGame]. This
/// screen owns the real timer and the pause between rounds, picks the texts,
/// and draws the pictures.
class OddOneOutGameScreen extends StatefulWidget {
  const OddOneOutGameScreen({
    super.key,
    required this.levelIndex,
    this.fruits = GamesImages.fruits,
    this.vegetables = GamesImages.vegetables,
    this.random,
    this.onFinished,
    this.savedProgress,
    this.onProgress,
  });

  /// The level number: 0, 1 or 2.
  final int levelIndex;

  final List<String> fruits;
  final List<String> vegetables;

  /// For tests only: makes the shuffle repeatable.
  final Random? random;

  /// Called once when a round ends: true if the child won, false if the
  /// level time is up.
  final ValueChanged<bool>? onFinished;

  /// A level left in the middle earlier today, to continue it. A snapshot
  /// that does not fit is ignored and a new round starts.
  final Map<String, Object?>? savedProgress;

  /// Called with a snapshot each time the round changes, or with null when
  /// there is nothing to continue (the round is over or not started).
  final ValueChanged<Map<String, Object?>?>? onProgress;

  @override
  State<OddOneOutGameScreen> createState() => _OddOneOutGameScreenState();
}

class _OddOneOutGameScreenState extends State<OddOneOutGameScreen>
    with ClockPausesInBackground<OddOneOutGameScreen> {
  static const Duration _roundPause = Duration(milliseconds: 1200);

  late final OddOneOutLevel _level;
  late final OddOneOutGame _game;

  Timer? _clock;

  @override
  Timer? get clock => _clock;

  @override
  void startClock() => _startClock();

  Timer? _roundTimer;
  final ReactionFeedback _feedback = ReactionFeedback();
  bool _hasReportedEnd = false;

  @override
  void initState() {
    super.initState();
    _level = OddOneOutLevel.all[widget.levelIndex];
    _game = OddOneOutGame(
      groupA: widget.fruits,
      groupB: widget.vegetables,
      itemsPerRound: _level.items,
      rounds: _level.rounds,
      seconds: _level.seconds,
      random: widget.random,
    );
    final saved = widget.savedProgress;
    if (saved != null) _game.restore(saved);
  }

  @override
  void dispose() {
    _clock?.cancel();
    _feedback.dispose();
    _roundTimer?.cancel();
    super.dispose();
  }

  void _startClock() {
    _clock = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(_game.tick);
      _reportProgress();
      if (_game.status != OddOneOutStatus.playing) {
        timer.cancel();
        _reportEnd();
      }
    });
  }

  void _reportEnd() {
    if (_hasReportedEnd || _game.status == OddOneOutStatus.playing) return;
    _hasReportedEnd = true;
    widget.onFinished?.call(_game.status == OddOneOutStatus.won);
  }

  void _onPick(int index) {
    final outcome = _game.pick(index);
    if (outcome == PickOutcome.ignored) return;
    _reportProgress();

    // The clock starts with the first picture of the game.
    if (_clock == null) _startClock();

    setState(() {});
    if (outcome == PickOutcome.correct) {
      _feedback.good();
    } else {
      _feedback.tryAgain();
    }

    if (_game.status == OddOneOutStatus.won) {
      _clock?.cancel();
      _reportEnd();
    }

    final hasNextRound = _game.status == OddOneOutStatus.playing;
    if (outcome == PickOutcome.correct && hasNextRound) {
      _roundTimer = Timer(_roundPause, () {
        if (!mounted) return;
        setState(_game.nextRound);
        _reportProgress();
      });
    }
  }

  void _reportProgress() => widget.onProgress?.call(_game.snapshot());

  void _newRound() {
    _clock?.cancel();
    _clock = null;
    _roundTimer?.cancel();
    _hasReportedEnd = false;
    setState(() {
      _game.restart();
      _feedback.clear();
    });
    _reportProgress();
  }

  @override
  Widget build(BuildContext context) {
    final items = _game.items;
    return GamePlayLayout(
      pageTitle: GamesTexts.levelTitle(widget.levelIndex),
      guide: GamesTexts.oddGuide,
      heading: GamesTexts.oddGameTitle,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            GamesTexts.roundOf(_game.round + 1, _level.rounds),
            style: GamesStyles.body(
              size: 14.5,
              weight: FontWeight.w500,
              color: GamesColors.inkSoft,
            ),
          ),
          const SizedBox(width: 12),
          TimeLabel(
            seconds: _game.remainingSeconds,
            style: GamesStyles.display(size: 20, color: GamesColors.text),
            iconSize: 26,
          ),
        ],
      ),
      timeFraction: _game.remainingFraction,
      feedback: _feedback,
      board: FilledGrid(
        columns: 2,
        itemCount: items.length,
        itemBuilder: (context, i) => _ItemView(
          key: ValueKey('item_$i'),
          item: items[i],
          onTap: () => _onPick(i),
        ),
      ),
      result: _game.status == OddOneOutStatus.playing
          ? null
          : EndPanel(
              won: _game.status == OddOneOutStatus.won,
              onPlayAgain: _newRound,
              onExit: () => Navigator.of(context).maybePop(),
            ),
    );
  }
}

class _ItemView extends StatelessWidget {
  const _ItemView({super.key, required this.item, required this.onTap});

  final OddItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        // A wrong picture fades, so the child sees it was already tried.
        opacity: item.isWrongPick ? 0.35 : 1,
        child: ThickBox(
          fill: Colors.white,
          border: item.isCorrectPick ? GamesColors.correct : GamesColors.edge,
          radius: BorderRadius.circular(24),
          padding: const EdgeInsets.all(6),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox.expand(child: GamesImage(item.image)),
          ),
        ),
      ),
    );
  }
}
