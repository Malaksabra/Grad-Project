import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// The small drawings of the app's sections. All of them share the same
/// flat style and the app's own colors, so they look like one family.
enum SectionArtKind { communication, routine, social, games, needs, signs }

/// One section drawing. It has no background of its own.
class SectionArt extends StatelessWidget {
  const SectionArt(this.kind, {super.key, this.size});

  final SectionArtKind kind;

  /// Leave empty to fill the space it is given.
  final double? size;

  @override
  Widget build(BuildContext context) {
    final art = AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(painter: _SectionArtPainter(kind)),
    );
    return ExcludeSemantics(
      child: size == null ? art : SizedBox.square(dimension: size, child: art),
    );
  }
}

class _SectionArtPainter extends CustomPainter {
  const _SectionArtPainter(this.kind);

  final SectionArtKind kind;

  // The drawings are made on a 100 x 100 board and scaled to the widget.
  static const double _board = 100;

  static const Color _teal = AppColors.primary;
  static const Color _tealDark = AppColors.primaryDark;
  static const Color _tealLight = AppColors.primaryRing;
  static const Color _gold = AppColors.secondary;
  static const Color _goldLight = AppColors.rewardRing;
  static const Color _skin = Color(0xFFF3D3B3);
  static const Color _skinShade = Color(0xFFE5BA92);
  static const Color _hairDark = Color(0xFF5B4032);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _board);
    switch (kind) {
      case SectionArtKind.communication:
        _communication(canvas);
      case SectionArtKind.routine:
        _routine(canvas);
      case SectionArtKind.social:
        _social(canvas);
      case SectionArtKind.games:
        _games(canvas);
      case SectionArtKind.needs:
        _needs(canvas);
      case SectionArtKind.signs:
        _signs(canvas);
    }
  }

  // Two speech bubbles: one talks, one answers.
  void _communication(Canvas canvas) {
    _box(canvas, 36, 46, 56, 38, 14, _gold);
    _triangle(canvas, const [
      Offset(74, 80),
      Offset(86, 80),
      Offset(85, 94),
    ], _gold);
    _box(canvas, 8, 12, 66, 46, 17, _teal);
    _triangle(canvas, const [
      Offset(20, 54),
      Offset(36, 54),
      Offset(20, 71),
    ], _teal);
    for (final x in const [26.0, 41.0, 56.0]) {
      _circle(canvas, Offset(x, 35), 4.6, Colors.white);
    }
  }

  // The sun behind a clock: the day, step by step.
  void _routine(Canvas canvas) {
    const sun = Offset(68, 32);
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final way = Offset(math.cos(angle), math.sin(angle));
      _line(canvas, sun + way * 22, sun + way * 28, _gold, 5);
    }
    _circle(canvas, sun, 17, _gold);
    const clock = Offset(42, 58);
    _circle(canvas, clock, 34, _teal);
    _circle(canvas, clock, 26, Colors.white);
    for (var i = 0; i < 4; i++) {
      final angle = i * math.pi / 2;
      final way = Offset(math.cos(angle), math.sin(angle));
      _circle(canvas, clock + way * 20, 2, _tealLight);
    }
    _line(canvas, clock, clock + const Offset(0, -15), _tealDark, 4.5);
    _line(canvas, clock, clock + const Offset(11, 6), _gold, 4.5);
    _circle(canvas, clock, 3.4, _tealDark);
  }

  // Two friends next to each other.
  void _social(Canvas canvas) {
    canvas
      ..save()
      ..clipRect(const Rect.fromLTWH(0, 0, 100, 90));
    _friend(canvas, const Offset(68, 38), _gold, _hairDark);
    _friend(canvas, const Offset(33, 44), _teal, const Color(0xFF3C2C24));
    canvas.restore();
    // A heart between them.
    _heart(canvas, const Offset(51, 14), 8, _gold);
  }

  void _friend(Canvas canvas, Offset face, Color shirt, Color hair) {
    _box(canvas, face.dx - 23, face.dy + 21, 46, 50, 20, shirt);
    _box(canvas, face.dx - 5, face.dy + 12, 10, 14, 5, _skinShade);
    _circle(canvas, face + const Offset(0, -2.5), 18.5, hair);
    canvas.drawOval(
      Rect.fromCenter(center: face + const Offset(0, 3), width: 31, height: 29),
      Paint()..color = _skin,
    );
    for (final x in const [-6.0, 6.0]) {
      _circle(canvas, face + Offset(x, 2), 1.9, AppColors.text);
    }
    _smile(canvas, face + const Offset(0, 8), 4.5, AppColors.text, 1.9);
  }

  // A game controller.
  void _games(Canvas canvas) {
    final body = Path()
      ..moveTo(28, 28)
      ..lineTo(72, 28)
      ..cubicTo(90, 28, 96, 54, 95, 68)
      ..cubicTo(94, 82, 80, 82, 74, 72)
      ..lineTo(68, 63)
      ..lineTo(32, 63)
      ..lineTo(26, 72)
      ..cubicTo(20, 82, 6, 82, 5, 68)
      ..cubicTo(4, 54, 10, 28, 28, 28)
      ..close();
    canvas.drawPath(body, Paint()..color = _teal);
    _box(canvas, 24, 34, 7, 22, 3, Colors.white);
    _box(canvas, 16.5, 41.5, 22, 7, 3, Colors.white);
    _circle(canvas, const Offset(72, 36.5), 4.6, _gold);
    _circle(canvas, const Offset(72, 53.5), 4.6, _gold);
    _circle(canvas, const Offset(63.5, 45), 4.6, _goldLight);
    _circle(canvas, const Offset(80.5, 45), 4.6, _goldLight);
    _box(canvas, 45, 42, 10, 5, 2.5, _tealLight);
  }

  // A child with a heart in the bubble: "I want".
  void _needs(Canvas canvas) {
    canvas
      ..save()
      ..clipRect(const Rect.fromLTWH(0, 0, 100, 92));
    _friend(canvas, const Offset(34, 52), _gold, _hairDark);
    canvas.restore();
    _box(canvas, 52, 10, 42, 34, 13, _teal);
    _triangle(canvas, const [
      Offset(58, 40),
      Offset(70, 40),
      Offset(56, 53),
    ], _teal);
    _heart(canvas, const Offset(73, 27), 9, Colors.white);
  }

  // An open hand that waves.
  void _signs(Canvas canvas) {
    canvas
      ..save()
      ..translate(48, 56)
      ..rotate(-0.12)
      ..translate(-48, -56);
    _box(canvas, 33, 76, 32, 20, 7, _teal);
    for (final (x, top) in const [
      (28.5, 22.0),
      (39.0, 14.0),
      (49.5, 16.0),
      (60.0, 25.0),
    ]) {
      _box(canvas, x, top, 9.2, 44, 4.6, _skin);
    }
    _box(canvas, 28.5, 44, 40.7, 38, 15, _skin);
    canvas
      ..save()
      ..translate(70, 60)
      ..rotate(0.75);
    _box(canvas, -5, -18, 10.5, 30, 5.2, _skin);
    canvas
      ..restore()
      ..restore();
    final wave = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..color = _gold;
    canvas
      ..drawArc(
        const Rect.fromLTWH(56, 4, 32, 32),
        -math.pi / 2,
        math.pi / 2,
        false,
        wave,
      )
      ..drawArc(
        const Rect.fromLTWH(8, 26, 26, 34),
        math.pi * 0.75,
        math.pi / 2,
        false,
        wave,
      );
  }

  void _box(
    Canvas canvas,
    double left,
    double top,
    double width,
    double height,
    double radius,
    Color color,
  ) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, width, height),
        Radius.circular(radius),
      ),
      Paint()..color = color,
    );
  }

  void _circle(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(center, radius, Paint()..color = color);
  }

  void _line(Canvas canvas, Offset from, Offset to, Color color, double width) {
    canvas.drawLine(
      from,
      to,
      Paint()
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  void _triangle(Canvas canvas, List<Offset> points, Color color) {
    canvas.drawPath(Path()..addPolygon(points, true), Paint()..color = color);
  }

  void _smile(
    Canvas canvas,
    Offset center,
    double half,
    Color color,
    double width,
  ) {
    canvas.drawPath(
      Path()
        ..moveTo(center.dx - half, center.dy)
        ..quadraticBezierTo(
          center.dx,
          center.dy + half,
          center.dx + half,
          center.dy,
        ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  void _heart(Canvas canvas, Offset center, double r, Color color) {
    final x = center.dx;
    final y = center.dy;
    canvas.drawPath(
      Path()
        ..moveTo(x, y + r)
        ..cubicTo(
          x - r * 1.7,
          y - r * 0.1,
          x - r * 0.8,
          y - r * 1.3,
          x,
          y - r * 0.4,
        )
        ..cubicTo(x + r * 0.8, y - r * 1.3, x + r * 1.7, y - r * 0.1, x, y + r)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _SectionArtPainter oldDelegate) =>
      oldDelegate.kind != kind;
}
