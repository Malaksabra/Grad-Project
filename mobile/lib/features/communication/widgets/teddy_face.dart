import 'package:flutter/material.dart';

import '../communication_colors.dart';

/// The teddy's face, drawn in code so no image file is needed.
class TeddyFace extends StatelessWidget {
  const TeddyFace({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(painter: _TeddyPainter());
  }
}

class _TeddyPainter extends CustomPainter {
  const _TeddyPainter();

  // The drawing is made on a 120 x 120 board and scaled to the widget size.
  static const double _board = 120;
  static const double _earRadius = 17;
  static const double _faceRadius = 44;
  static const double _faceBorderWidth = 3;
  static const double _cheekRadius = 8;
  static const double _cheekAlpha = 0.55;
  static const double _eyeRadius = 5;
  static const double _mouthWidth = 3;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _board);

    _circle(canvas, const Offset(28, 30), _earRadius, CommunicationColors.teddyEar);
    _circle(canvas, const Offset(92, 30), _earRadius, CommunicationColors.teddyEar);

    const faceCenter = Offset(60, 66);
    _circle(canvas, faceCenter, _faceRadius, CommunicationColors.teddyFace);
    canvas.drawCircle(
      faceCenter,
      _faceRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _faceBorderWidth
        ..color = CommunicationColors.teddyEar,
    );

    final cheekColor = CommunicationColors.teddyCheek.withValues(
      alpha: _cheekAlpha,
    );
    _circle(canvas, const Offset(36, 76), _cheekRadius, cheekColor);
    _circle(canvas, const Offset(84, 76), _cheekRadius, cheekColor);

    _oval(canvas, const Offset(60, 80), 38, 28, Colors.white);
    _circle(canvas, const Offset(45, 58), _eyeRadius, CommunicationColors.teddyEye);
    _circle(canvas, const Offset(75, 58), _eyeRadius, CommunicationColors.teddyEye);
    _oval(canvas, const Offset(60, 74), 12, 8, CommunicationColors.teddyNose);

    canvas.drawPath(
      Path()
        ..moveTo(51, 85)
        ..quadraticBezierTo(60, 93, 69, 85),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _mouthWidth
        ..strokeCap = StrokeCap.round
        ..color = CommunicationColors.teddyNose,
    );
  }

  void _circle(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(center, radius, Paint()..color = color);
  }

  void _oval(
    Canvas canvas,
    Offset center,
    double width,
    double height,
    Color color,
  ) {
    canvas.drawOval(
      Rect.fromCenter(center: center, width: width, height: height),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
