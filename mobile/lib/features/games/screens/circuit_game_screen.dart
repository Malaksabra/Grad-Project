import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/feedback/reaction_overlay.dart';
import '../games_colors.dart';
import '../games_styles.dart';
import '../games_texts.dart';
import '../logic/circuit_game.dart';
import '../models/circuit_level.dart';
import '../widgets/circuit_tile_view.dart';
import '../widgets/clock_pauses_in_background.dart';
import '../widgets/end_panel.dart';
import '../widgets/game_play_layout.dart';
import '../widgets/time_label.dart';

/// The "connect the circuit" page. The rules live in [CircuitGame]. This
/// screen owns the real timer, picks the texts, and draws the tiles.
class CircuitGameScreen extends StatefulWidget {
  const CircuitGameScreen({
    super.key,
    required this.levelIndex,
    this.random,
    this.onFinished,
    this.savedProgress,
    this.onProgress,
  });

  /// The level number: 0, 1 or 2.
  final int levelIndex;

  /// For tests only: makes the board repeatable.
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
  State<CircuitGameScreen> createState() => _CircuitGameScreenState();
}

class _CircuitGameScreenState extends State<CircuitGameScreen>
    with ClockPausesInBackground<CircuitGameScreen> {
  static const double _gap = 6;

  late final CircuitLevel _level;
  late final CircuitGame _game;

  Timer? _clock;

  @override
  Timer? get clock => _clock;

  @override
  void startClock() => _startClock();

  final ReactionFeedback _feedback = ReactionFeedback();
  bool _hasReportedEnd = false;

  // How many quarter turns each tile is drawn with. It only grows, so a tile
  // always turns clockwise, even from the fourth turn back to the first.
  List<int> _spins = [];

  // Changes with every new board, so the tiles do not spin into place.
  int _board = 0;

  @override
  void initState() {
    super.initState();
    _level = CircuitLevel.all[widget.levelIndex];
    _game = CircuitGame(
      size: _level.size,
      turnedTiles: _level.turnedTiles,
      fillEmpty: _level.fillEmpty,
      seconds: _level.seconds,
      random: widget.random,
    );
    final saved = widget.savedProgress;
    if (saved != null) _game.restore(saved);
    _resetSpins();
  }

  @override
  void dispose() {
    _clock?.cancel();
    _feedback.dispose();
    super.dispose();
  }

  void _resetSpins() {
    _spins = [for (var i = 0; i < _game.tileCount; i++) _game.tileAt(i).turns];
    _board++;
  }

  void _startClock() {
    _clock = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(_game.tick);
      _reportProgress();
      if (_game.status != CircuitStatus.playing) {
        timer.cancel();
        _reportEnd();
      }
    });
  }

  void _reportEnd() {
    if (_hasReportedEnd || _game.status == CircuitStatus.playing) return;
    _hasReportedEnd = true;
    widget.onFinished?.call(_game.status == CircuitStatus.won);
  }

  void _reportProgress() => widget.onProgress?.call(_game.snapshot());

  int _poweredCount() {
    var count = 0;
    for (var i = 0; i < _game.tileCount; i++) {
      if (_game.isPowered(i)) count++;
    }
    return count;
  }

  void _onTileTap(int index) {
    final poweredBefore = _poweredCount();
    final outcome = _game.tap(index);
    if (outcome == CircuitTapOutcome.ignored) return;
    _reportProgress();

    // The clock starts with the first turn of the round.
    if (_clock == null) _startClock();

    setState(() => _spins[index]++);
    // The power reached more tiles: balloons. Turning a tile is never wrong
    // (it may need more turns), so there is no "try again" here.
    if (outcome == CircuitTapOutcome.solved ||
        _poweredCount() > poweredBefore) {
      _feedback.good();
    }

    if (_game.status == CircuitStatus.won) {
      _clock?.cancel();
      _reportEnd();
    }
  }

  void _newRound() {
    _clock?.cancel();
    _clock = null;
    _hasReportedEnd = false;
    setState(() {
      _game.restart();
      _resetSpins();
      _feedback.clear();
    });
    _reportProgress();
  }

  @override
  Widget build(BuildContext context) {
    return GamePlayLayout(
      pageTitle: GamesTexts.levelTitle(widget.levelIndex),
      guide: GamesTexts.circuitGuide,
      heading: GamesTexts.circuitGameTitle,
      trailing: TimeLabel(
        seconds: _game.remainingSeconds,
        style: GamesStyles.display(size: 20, color: GamesColors.text),
        iconSize: 26,
      ),
      timeFraction: _game.remainingFraction,
      feedback: _feedback,
      // North must stay up and east must stay right in the right-to-left
      // app, so the board is always laid from left to right.
      board: Directionality(
        textDirection: TextDirection.ltr,
        child: LayoutBuilder(
          builder: (context, box) {
            final side = min(box.maxWidth, box.maxHeight);
            final size = _game.size;
            final tile = (side - _gap * (size - 1)) / size;
            return Center(
              child: SizedBox.square(
                dimension: side,
                child: Column(
                  children: [
                    for (var row = 0; row < size; row++) ...[
                      if (row > 0) const SizedBox(height: _gap),
                      Row(
                        children: [
                          for (var column = 0; column < size; column++) ...[
                            if (column > 0) const SizedBox(width: _gap),
                            SizedBox.square(
                              dimension: tile,
                              child: _buildTile(row * size + column),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
      // When the child wins, the lit circuit stays visible and the end panel
      // sits under it. When the time is up, the panel covers it.
      resultCoversBoard: _game.status != CircuitStatus.won,
      result: _game.status == CircuitStatus.playing
          ? null
          : EndPanel(
              won: _game.status == CircuitStatus.won,
              compact: _game.status == CircuitStatus.won,
              onPlayAgain: _newRound,
              onExit: () => Navigator.of(context).maybePop(),
            ),
    );
  }

  Widget _buildTile(int index) {
    final tile = _game.tileAt(index);
    return CircuitTileView(
      key: ValueKey('tile_$index'),
      kind: tile.kind,
      spins: _spins[index],
      board: _board,
      isPowered: _game.isPowered(index),
      onTap: tile.canTurn ? () => _onTileTap(index) : null,
    );
  }
}
