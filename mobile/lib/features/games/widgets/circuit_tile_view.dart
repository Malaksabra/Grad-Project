import 'package:flutter/material.dart';

import '../games_colors.dart';
import '../games_texts.dart';
import '../logic/circuit_game.dart';

/// One tile of the "connect the circuit" board. It turns a quarter turn
/// each time [spins] grows.
class CircuitTileView extends StatelessWidget {
  const CircuitTileView({
    super.key,
    required this.kind,
    required this.spins,
    required this.isPowered,
    this.board = 0,
    this.onTap,
  });

  final TileKind kind;

  /// How many quarter turns the tile is drawn with. It only grows, so a tile
  /// always turns clockwise.
  final int spins;

  /// Changes with every new board, so the tiles do not spin into place.
  final int board;

  final bool isPowered;

  /// Null for a tile that cannot turn.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final canTurn = onTap != null;
    return Semantics(
      button: canTurn,
      label: canTurn ? GamesTexts.circuitTileLabel : null,
      child: GestureDetector(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: kind == TileKind.empty
                ? GamesColors.circuitEmpty
                : GamesColors.circuitTile,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: GamesColors.circuitTileEdge, width: 2),
          ),
          child: AnimatedRotation(
            key: ValueKey(board),
            turns: spins / 4,
            duration: const Duration(milliseconds: 180),
            // The glow stays inside the tile.
            child: ClipRect(
              child: CustomPaint(
                painter: _TilePainter(kind: kind, isPowered: isPowered),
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
