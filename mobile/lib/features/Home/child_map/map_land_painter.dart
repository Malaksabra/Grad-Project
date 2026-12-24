import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../child_profile/character/drawing.dart';
import 'map_layout.dart';

/// The land of the child's map: two clouds, calm hills and the road.
/// Nothing on it moves.
class MapLandPainter extends CustomPainter {
  const MapLandPainter();

  static const Color _farHill = Color(0xFFCBE1E4);
  static const Color _sandLight = Color(0xFFF3D9AE);
  static const double _roadWidth = 34;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = MapLayout.scaleFor(size);
    final origin = MapLayout.originFor(size);
    final stretch = MapLayout.stretchFor(size);
    final middle = MapLayout.board.center.dy;
    final visible = Rect.fromLTRB(
      -origin.dx / scale,
      -origin.dy / scale,
      (size.width - origin.dx) / scale,
      // Under the phone's bottom bar too.
      (size.height - origin.dy) / scale + 200,
    );
    canvas
      ..save()
      ..translate(origin.dx, origin.dy)
      ..scale(scale)
      ..translate(0, middle)
      ..scale(1, stretch)
      ..translate(0, -middle);

    _cloud(canvas, 84, 206, 0.62);
    _cloud(canvas, 352, 170, 0.34);
    _hill(canvas, visible, _farHill, start: 250, end: 190, (path) {
      path
        ..cubicTo(70, 200, 150, 196, 230, 220)
        ..cubicTo(310, 244, 350, 214, 390, 190);
    });
    _hill(canvas, visible, AppColors.rewardRing, start: 440, end: 380, (path) {
      path
        ..cubicTo(90, 392, 170, 404, 250, 420)
        ..cubicTo(330, 436, 350, 402, 390, 380);
    });
    _hill(canvas, visible, _sandLight, start: 600, end: 552, (path) {
      path
        ..cubicTo(90, 562, 170, 576, 250, 588)
        ..cubicTo(330, 600, 350, 574, 390, 552);
    });
    canvas.linePath(MapLayout.road, AppColors.rewardSoft, _roadWidth);
    canvas.restore();
  }

  void _cloud(Canvas canvas, double x, double y, double scale) {
    canvas.placed(x, y, scale: scale, () {
      canvas
        ..oval(0, 0, 150, 54, Colors.white)
        ..oval(-34, -20, 70, 60, Colors.white)
        ..oval(24, -28, 84, 76, Colors.white);
    });
  }

  /// A hill whose top starts at [start] on the left of the board and ends at
  /// [end] on its right. Wider screens show more of the land beside it.
  void _hill(
    Canvas canvas,
    Rect visible,
    Color color,
    void Function(Path path) top, {
    required double start,
    required double end,
  }) {
    final left = visible.left - 1;
    final right = visible.right + 1;
    final path = Path()
      ..moveTo(left, visible.bottom)
      ..lineTo(left, start)
      ..lineTo(0, start);
    top(path);
    path
      ..lineTo(right, end)
      ..lineTo(right, visible.bottom)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant MapLandPainter oldDelegate) => false;
}
