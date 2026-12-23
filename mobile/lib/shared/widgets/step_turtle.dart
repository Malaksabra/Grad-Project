import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// The app's friend: a calm little turtle. It moves slowly and gets there
/// step by step, like the name of the app. Drawn in code, in the app's own
/// colors, so it stays sharp at any size.
class StepTurtle extends StatelessWidget {
  const StepTurtle({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: const CustomPaint(painter: _TurtlePainter()),
      ),
    );
  }
}

class _TurtlePainter extends CustomPainter {
  const _TurtlePainter();

  // The drawing is made on a 100 x 100 board and scaled to the widget.
  static const double _board = 100;

  static const Color _shell = AppColors.primary;
  static const Color _shellSpot = Color(0xFF4F939D);
  static const Color _skin = Color(0xFFBFE0D8);
  static const Color _skinShade = Color(0xFF9CCBC1);
  static const Color _scarf = AppColors.secondary;
  static const Color _scarfShade = Color(0xFFC98B3D);
  static const Color _cheek = Color(0x99EDB99A);
  static const Color _ink = AppColors.text;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _board);
    _paintShell(canvas);
    _paintLimbs(canvas);
    _paintBody(canvas);
    _paintHead(canvas);
    _paintFace(canvas);
  }

  void _paintShell(Canvas canvas) {
    _oval(canvas, const Offset(50, 50), 88, 80, _shell);
    // The spots that show around the head.
    _oval(canvas, const Offset(50, 17), 19, 9, _shellSpot);
    _oval(canvas, const Offset(24, 27), 13, 12, _shellSpot);
    _oval(canvas, const Offset(76, 27), 13, 12, _shellSpot);
    _oval(canvas, const Offset(13, 48), 9, 14, _shellSpot);
    _oval(canvas, const Offset(87, 48), 9, 14, _shellSpot);
  }

  void _paintLimbs(Canvas canvas) {
    _oval(canvas, const Offset(32, 91), 21, 14, _skinShade);
    _oval(canvas, const Offset(68, 91), 21, 14, _skinShade);
    _tilted(canvas, const Offset(17, 70), 14, 23, 0.6, _skin);
    _tilted(canvas, const Offset(83, 70), 14, 23, -0.6, _skin);
  }

  void _paintBody(Canvas canvas) {
    _oval(canvas, const Offset(50, 78), 46, 30, AppColors.rewardSoft);
  }

  void _paintHead(Canvas canvas) {
    // The scarf shows under the chin.
    _oval(canvas, const Offset(50, 73), 42, 15, _scarfShade);
    _oval(canvas, const Offset(50, 71), 42, 14, _scarf);
    _tilted(canvas, const Offset(62, 81), 9, 15, -0.25, _scarf);
    _oval(canvas, const Offset(50, 46), 58, 53, _skin);
  }

  void _paintFace(Canvas canvas) {
    for (final x in const [37.0, 63.0]) {
      _oval(canvas, Offset(x, 45), 10, 12, _ink);
      _oval(canvas, Offset(x + 1.8, 42), 3.8, 4.2, Colors.white);
    }
    _oval(canvas, const Offset(28, 55), 9, 6, _cheek);
    _oval(canvas, const Offset(72, 55), 9, 6, _cheek);
    canvas.drawPath(
      Path()
        ..moveTo(42, 55)
        ..quadraticBezierTo(50, 63.5, 58, 55),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round
        ..color = _ink,
    );
  }

  void _oval(Canvas canvas, Offset center, double w, double h, Color color) {
    canvas.drawOval(
      Rect.fromCenter(center: center, width: w, height: h),
      Paint()..color = color,
    );
  }

  void _tilted(
    Canvas canvas,
    Offset center,
    double w,
    double h,
    double angle,
    Color color,
  ) {
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(angle);
    _oval(canvas, Offset.zero, w, h, color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TurtlePainter oldDelegate) => false;
}
