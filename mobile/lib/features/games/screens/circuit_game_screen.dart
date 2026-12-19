import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/feedback/reaction_overlay.dart';
import '../games_colors.dart';
import '../games_styles.dart';
import '../games_texts.dart';
import '../logic/circuit_game.dart';
import '../models/circuit_level.dart';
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
    return Semantics(
      button: tile.canTurn,
      label: tile.canTurn ? GamesTexts.circuitTileLabel : null,
      child: GestureDetector(
        key: ValueKey('tile_$index'),
        onTap: tile.canTurn ? () => _onTileTap(index) : null,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tile.kind == TileKind.empty
                ? GamesColors.circuitEmpty
                : GamesColors.circuitTile,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: GamesColors.circuitTileEdge, width: 2),
          ),
          child: AnimatedRotation(
            key: ValueKey('spin_${_board}_$index'),
            turns: _spins[index] / 4,
            duration: const Duration(milliseconds: 180),
            // The glow stays inside the tile.
            child: ClipRect(
              child: CustomPaint(
                painter: _TilePainter(
                  kind: tile.kind,
                  isPowered: _game.isPowered(index),
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws one tile before it is turned: the pipe reaches north (and south for
/// a straight pipe, east for a corner). [AnimatedRotation] turns it.
class _TilePainter extends CustomPainter {
  _TilePainter({required this.kind, required this.isPowered});

  final TileKind kind;
  final bool isPowered;

  @override
  void paint(Canvas canvas, Size size) {
    if (kind == TileKind.empty) return;
    final center = size.center(Offset.zero);
    final width = size.shortestSide * 0.2;
    final color = isPowered
        ? GamesColors.circuitPower
        : GamesColors.circuitPipe;

    final ends = <Offset>[
      Offset(center.dx, 0),
      if (kind == TileKind.straight) Offset(center.dx, size.height),
      if (kind == TileKind.corner) Offset(size.width, center.dy),
    ];

    // Flat ends stop exactly at the tile's edge, so a pipe never spills onto
    // the next tile. A dot in the middle rounds the bend.
    void drawPipes(Paint paint) {
      for (final end in ends) {
        canvas.drawLine(center, end, paint..strokeCap = StrokeCap.butt);
      }
      canvas.drawCircle(
        center,
        paint.strokeWidth / 2,
        Paint()
          ..color = paint.color
          ..maskFilter = paint.maskFilter,
      );
    }

    if (isPowered) {
      // A soft glow under the lit pipe.
      drawPipes(
        Paint()
          ..color = GamesColors.circuitPower.withValues(alpha: 0.45)
          ..strokeWidth = width * 1.9
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
    drawPipes(
      Paint()
        ..color = color
        ..strokeWidth = width,
    );

    if (kind == TileKind.start || kind == TileKind.end) {
      final radius = size.shortestSide * 0.24;
      final isLamp = kind == TileKind.end;
      final fill = isLamp
          ? (isPowered ? GamesColors.circuitLamp : GamesColors.circuitTile)
          : GamesColors.circuitPower;
      if (isPowered) {
        canvas.drawCircle(
          center,
          radius * 1.5,
          Paint()
            ..color = fill.withValues(alpha: 0.5)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
        );
      }
      canvas.drawCircle(center, radius, Paint()..color = fill);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = isPowered ? Colors.white : GamesColors.circuitPipe
          ..style = PaintingStyle.stroke
          ..strokeWidth = width * 0.35,
      );
    }
  }

  @override
  bool shouldRepaint(_TilePainter old) =>
      old.kind != kind || old.isPowered != isPowered;
}
