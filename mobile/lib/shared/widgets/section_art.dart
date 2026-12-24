import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../features/child_profile/character/drawing.dart';

/// The small drawings of the app's sections. All of them share the same
/// flat style and the app's own colors, so they look like one family.
enum SectionArtKind {
  communication,
  routine,
  social,
  games,
  needs,
  signs,
  daySteps,
  selfReliance,
  playTogether,
  takingTurns,
  sharing,
  feelings,
  sessions,
  childAtHome,
  report,
  stories,
}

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
  // Warm white, so it shows on a white box too.
  static const Color _paper = AppColors.rewardSoft;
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
      case SectionArtKind.daySteps:
        _daySteps(canvas);
      case SectionArtKind.selfReliance:
        _selfReliance(canvas);
      case SectionArtKind.playTogether:
        _playTogether(canvas);
      case SectionArtKind.takingTurns:
        _takingTurns(canvas);
      case SectionArtKind.sharing:
        _sharing(canvas);
      case SectionArtKind.feelings:
        _feelings(canvas);
      case SectionArtKind.sessions:
        _sessions(canvas);
      case SectionArtKind.childAtHome:
        _childAtHome(canvas);
      case SectionArtKind.report:
        _report(canvas);
      case SectionArtKind.stories:
        _stories(canvas);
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

  // The steps of the day on a board: two are done, one is left.
  void _daySteps(Canvas canvas) {
    _box(canvas, 18, 16, 64, 76, 13, _teal);
    _box(canvas, 25, 25, 50, 60, 8, Colors.white);
    _box(canvas, 36, 9, 28, 14, 6, _gold);
    for (final (y, isDone) in const [
      (38.0, true),
      (55.0, true),
      (72.0, false),
    ]) {
      _circle(canvas, Offset(66, y), 6.2, isDone ? _teal : _tealLight);
      if (isDone) _check(canvas, Offset(66, y), Colors.white);
      _box(canvas, 32, y - 2.75, isDone ? 25 : 18, 5.5, 2.75, _goldLight);
    }
  }

  // A child who holds the brush without help.
  void _selfReliance(Canvas canvas) {
    canvas
      ..save()
      ..clipRect(const Rect.fromLTWH(0, 0, 100, 92))
      ..save()
      ..translate(-9, -11)
      ..scale(1.22);
    _friend(canvas, const Offset(43, 42), _teal, _hairDark);
    canvas.restore();
    // The arm, then the brush in the hand.
    _line(canvas, const Offset(61, 86), const Offset(76, 66), _tealDark, 12);
    // The bristles point at the child.
    for (final y in const [22.0, 27.5, 33.0, 38.5]) {
      _line(canvas, Offset(66, y), Offset(75, y), _teal, 4);
    }
    _line(canvas, const Offset(77, 20), const Offset(79, 78), _gold, 7);
    _circle(canvas, const Offset(78, 61), 7.5, _skin);
    canvas.restore();
  }

  // Two friends with one ball.
  void _playTogether(Canvas canvas) {
    canvas
      ..save()
      ..clipRect(const Rect.fromLTWH(0, 0, 100, 90));
    _friend(canvas, const Offset(26, 35), _teal, const Color(0xFF3C2C24));
    _friend(canvas, const Offset(74, 35), _gold, _hairDark);
    canvas.restore();
    const ball = Offset(50, 77);
    _circle(canvas, ball, 17, _tealDark);
    _circle(canvas, ball, 14.5, Colors.white);
    _circle(canvas, ball, 5.2, _tealDark);
    for (var i = 0; i < 5; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / 5;
      final way = Offset(math.cos(angle), math.sin(angle));
      _line(canvas, ball + way * 5, ball + way * 11, _tealDark, 1.8);
      _circle(canvas, ball + way * 11.8, 2.6, _tealDark);
    }
  }

  // Paints between two arrows: my turn, then yours.
  void _takingTurns(Canvas canvas) {
    const center = Offset(50, 50);
    _turnArrow(canvas, center, -math.pi * 0.95, _teal);
    _turnArrow(canvas, center, math.pi * 0.05, _gold);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 54, height: 47),
      Paint()..color = _skin,
    );
    _circle(canvas, const Offset(59, 61), 5.5, AppColors.primarySoft);
    for (final (x, y, color) in const [
      (36.0, 45.0, _teal),
      (47.0, 36.0, _gold),
      (61.0, 40.0, Color(0xFFD9806A)),
      (41.0, 59.0, Color(0xFF7FB48F)),
    ]) {
      _circle(canvas, Offset(x, y), 5.4, color);
    }
  }

  void _turnArrow(Canvas canvas, Offset center, double start, Color color) {
    const radius = 39.0;
    const sweep = math.pi * 0.74;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    final end = start + sweep;
    final out = Offset(math.cos(end), math.sin(end));
    final ahead = Offset(-out.dy, out.dx);
    final tip = center + out * radius;
    _triangle(canvas, [
      tip + out * 9.5,
      tip - out * 9.5,
      tip + ahead * 14,
    ], color);
  }

  // One hand gives a present, the other one takes it.
  void _sharing(Canvas canvas) {
    _line(canvas, const Offset(6, 88), const Offset(19, 78), _teal, 17);
    _line(canvas, const Offset(94, 88), const Offset(81, 78), _tealDark, 17);
    _line(canvas, const Offset(24, 75), const Offset(42, 78), _skin, 12);
    _line(canvas, const Offset(76, 75), const Offset(58, 78), _skinShade, 12);
    _box(canvas, 27, 40, 46, 34, 5, _gold);
    _box(canvas, 23, 30, 54, 14, 5, const Color(0xFFC98B3D));
    _box(canvas, 45.5, 30, 9, 44, 0, Colors.white);
    final bow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5
      ..color = _teal;
    for (final side in const [-1.0, 1.0]) {
      canvas
        ..save()
        ..translate(50 + side * 9.5, 21)
        ..rotate(side * 0.45)
        ..drawOval(
          Rect.fromCenter(center: Offset.zero, width: 17, height: 11),
          bow,
        )
        ..restore();
    }
    _circle(canvas, const Offset(50, 27), 4.8, _tealDark);
  }

  // A happy face and a sad one: each feels something else.
  void _feelings(Canvas canvas) {
    const happy = Offset(64, 35);
    const sad = Offset(34, 64);
    _circle(canvas, happy, 27, _gold);
    for (final x in const [-9.0, 9.0]) {
      _circle(canvas, happy + Offset(x, -5), 3, AppColors.text);
    }
    _smile(canvas, happy + const Offset(0, 6), 10, AppColors.text, 3.2);
    _circle(canvas, sad, 30, Colors.white);
    _circle(canvas, sad, 27, _tealLight);
    for (final x in const [-9.0, 9.0]) {
      _circle(canvas, sad + Offset(x, -4), 3, AppColors.text);
    }
    _smile(canvas, sad + const Offset(0, 13), -8, AppColors.text, 3.2);
    // A tear.
    canvas.drawOval(
      Rect.fromCenter(
        center: sad + const Offset(12, 6),
        width: 5.5,
        height: 8.5,
      ),
      Paint()..color = _teal,
    );
    _heart(canvas, const Offset(82, 78), 9, _teal);
  }

  // The specialist talks with the child, who answers with a star.
  void _sessions(Canvas canvas) {
    canvas
      ..save()
      ..clipRect(const Rect.fromLTWH(0, 0, 100, 92));
    // Her long hair, behind her.
    _box(canvas, 10, 28, 44, 42, 19, _hairDark);
    _friend(canvas, const Offset(32, 40), _teal, _hairDark);
    canvas
      ..save()
      ..translate(74, 66)
      ..scale(0.78);
    _friend(canvas, Offset.zero, _gold, const Color(0xFF3C2C24));
    canvas
      ..restore()
      ..restore();
    _box(canvas, 58, 6, 36, 29, 11, _tealLight);
    _triangle(canvas, const [
      Offset(68, 32),
      Offset(80, 32),
      Offset(75, 42),
    ], _tealLight);
    _star(canvas, const Offset(76, 20.5), 9.5, _gold);
  }

  // A home with a heart in it.
  void _childAtHome(Canvas canvas) {
    _box(canvas, 66, 14, 11, 26, 3, _tealDark);
    _box(canvas, 19, 42, 62, 48, 7, _paper);
    canvas.drawPath(
      Path()
        ..moveTo(12, 47)
        ..lineTo(50, 15)
        ..lineTo(88, 47),
      Paint()
        ..color = _teal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 11
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    _triangle(canvas, const [
      Offset(50, 22),
      Offset(78, 46),
      Offset(22, 46),
    ], _paper);
    _heart(canvas, const Offset(50, 45), 10, _gold);
    _box(canvas, 41, 64, 18, 26, 6, _teal);
    _circle(canvas, const Offset(54.5, 78), 1.8, _goldLight);
    for (final x in const [25.5, 64.5]) {
      _box(canvas, x, 64, 10, 11, 3, _tealLight);
    }
    _line(canvas, const Offset(10, 91), const Offset(90, 91), _tealLight, 4);
  }

  // A page with bars that go up to a star.
  void _report(Canvas canvas) {
    _box(canvas, 14, 10, 72, 82, 12, _paper);
    _box(canvas, 23, 20, 28, 6, 3, _tealLight);
    _box(canvas, 23, 31, 18, 5, 2.5, AppColors.track);
    for (final (x, top, color) in const [
      (24.0, 63.0, _tealLight),
      (38.0, 54.0, _goldLight),
      (52.0, 45.0, _gold),
      (66.0, 36.0, _teal),
    ]) {
      _box(canvas, x, top, 10, 80 - top, 4, color);
    }
    _line(canvas, const Offset(23, 83), const Offset(77, 83), _tealDark, 3);
    _star(canvas, const Offset(71, 23), 9.5, _gold);
  }

  // An open book with a star on its page.
  void _stories(Canvas canvas) {
    canvas
      ..fill(
        'M50 30C38 20 22 19 8 23V79C22 75 38 77 50 87C62 77 78 75 92 79V23C78 '
        '19 62 20 50 30Z',
        _teal,
      )
      ..fill('M50 33C39 25 26 24 14 27V72C27 69 40 71 50 79Z', Colors.white)
      ..fill('M50 33C61 25 74 24 86 27V72C73 69 60 71 50 79Z', _paper)
      ..line('M50 33V79', _tealLight, 2.5)
      ..line(
        'M22 39Q32 37 42 42M22 49Q32 47 42 52M22 59Q32 57 38 60',
        _tealLight,
        3.6,
      )
      ..star(68, 49, _gold, scale: 1.05);
  }

  void _star(Canvas canvas, Offset center, double r, Color color) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final angle = -math.pi / 2 + i * math.pi / 5;
      final reach = i.isEven ? r : r * 0.52;
      final point = center + Offset(math.cos(angle), math.sin(angle)) * reach;
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    path.close();
    canvas
      ..drawPath(path, Paint()..color = color)
      // Soft corners.
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.28
          ..strokeJoin = StrokeJoin.round,
      );
  }

  void _check(Canvas canvas, Offset center, Color color) {
    canvas.drawPath(
      Path()
        ..moveTo(center.dx - 2.8, center.dy + 0.2)
        ..lineTo(center.dx - 0.8, center.dy + 2.4)
        ..lineTo(center.dx + 3, center.dy - 2.2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.9
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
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
