import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/child/child_gender.dart';
import '../../core/theme/app_colors.dart';
import '../child_profile/character/drawing.dart';
import 'app_name_logo.dart';
import 'easing.dart';
import 'opening_road.dart';
import 'walking_child.dart';

/// The opening scene. The app's icon grows over the screen, its footprint
/// lands on a road of stones and its star goes up to the sky. Then the child
/// walks to the star, or, before the parents said who the child is, only the
/// steps go to it.
class OpeningPainter extends CustomPainter {
  OpeningPainter({required this.seconds, required this.gender})
    : super(repaint: seconds);

  /// The time since the scene started.
  final Animation<double> seconds;

  /// Null before the parents answered.
  final ChildGender? gender;

  final AppNameLogo _name = AppNameLogo();

  // The scene is made on this board. Taller screens show more sky and sand,
  // and wider ones more road.
  static const Size _board = Size(390, 844);
  static const double _smallestHeight = 660;
  static const double _nameY = 612;

  static const Color _stone = Color(0xFF5C9BA4);
  static const Color _farHill = Color(0xFFCBE1E4);
  static const Color _sandShade = Color(0xFFDDB67A);
  static const Color _sandLight = Color(0xFFF3D9AE);

  // The icon, on a board of 200: the footprint, its star and the small
  // print behind. The small print leaves the screen with the color.
  static const Offset _iconPrint = Offset(93, 98);
  static const double _iconPrintScale = 0.84;
  static const double _iconPrintTurn = -16;
  static const Offset _iconStar = Offset(85.5, 70.5);
  static const double _iconStarScale = 2.3;
  static const double _iconStarTurn = -14;

  /// The icon is this big when the phone opens the app.
  static const double _launchIconSize = 192;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(
      size.width / _board.width,
      size.height / _smallestHeight,
    );
    canvas
      ..clipRect(Offset.zero & size)
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-_board.width / 2, -_board.height / 2);
    final visible = Rect.fromCenter(
      center: _board.center(Offset.zero),
      width: size.width / scale,
      height: size.height / scale,
    );

    final now = seconds.value;
    final onRoad = now - OpeningTimes.roadStart;
    if (now >= OpeningTimes.printLeaves) _paintScene(canvas, visible, onRoad);
    if (now < OpeningTimes.printLands) {
      _paintIcon(
        canvas,
        visible,
        now,
        launchScale: _launchIconSize / 200 / scale,
      );
    }
  }

  // ---------- the icon opens

  void _paintIcon(
    Canvas canvas,
    Rect visible,
    double now, {
    required double launchScale,
  }) {
    final grown = easeInOut(part(now, 0, OpeningTimes.iconGrown));
    final scale = mix(launchScale, 1.95, grown);
    final center = Offset(195, mix(422, 390, grown));
    Offset onBoard(Offset point) =>
        center + (point - const Offset(100, 100)) * scale;

    final leaving = part(
      now,
      OpeningTimes.printLeaves,
      OpeningTimes.printLeaves + 0.5,
    );
    canvas.drawRect(
      visible,
      Paint()..color = AppColors.primary.withValues(alpha: 1 - leaving),
    );
    final small = onBoard(const Offset(150, 152));
    _sole(
      canvas,
      small,
      scale: 0.25 * scale,
      turn: -26,
      isMirrored: true,
      color: _stone.withValues(alpha: 1 - leaving),
    );
    if (leaving > 0) {
      // The ground comes up from below, over the color.
      canvas.placed(0, 410 * (1 - easeOut(leaving)), () {
        _paintGround(canvas, visible);
      });
    }

    final flying = easeInOut(
      part(now, OpeningTimes.printLeaves, OpeningTimes.printLands),
    );
    final arc = math.sin(flying * math.pi);
    final print = Offset.lerp(
      onBoard(_iconPrint),
      _printOn(OpeningRoad.homeStone),
      flying,
    )!;
    _sole(
      canvas,
      print.translate(0, -46 * arc),
      scale: mix(_iconPrintScale * scale, 0.15, flying),
      turn: mix(_iconPrintTurn, -90, flying),
      flatness: mix(1, 0.62, flying),
    );
    final star = Offset.lerp(
      onBoard(_iconStar),
      WalkingChild.starInSky,
      flying,
    )!;
    canvas.star(
      star.dx,
      star.dy - 18 * arc,
      AppColors.secondary,
      scale: mix(_iconStarScale * scale, WalkingChild.starScale, flying),
      turn: mix(
        _iconStarTurn,
        WalkingChild.starTurn(now - OpeningTimes.roadStart),
        flying,
      ),
    );
  }

  // ---------- the road

  void _paintScene(Canvas canvas, Rect visible, double time) {
    _paintSky(canvas, visible, time);
    if (time >= OpeningTimes.printLeaves + 0.5 - OpeningTimes.roadStart) {
      _paintGround(canvas, visible);
    }
    final child = gender;
    if (child == null) {
      _paintSteps(canvas, time);
      _paintRestingStar(canvas, time);
      _name.paint(canvas, time - OpeningTimes.stepsEnd - 0.1, y: _nameY);
      return;
    }

    _paintWalkedStones(canvas, time);
    if (time < OpeningTimes.walkEnd && _hasLanded(time)) {
      _skyStar(canvas, time);
    }
    WalkingChild(child).paint(canvas, time);
    _name.paint(canvas, time - OpeningTimes.walkEnd + 0.55, y: _nameY);
  }

  bool _hasLanded(double time) =>
      time >= OpeningTimes.printLands - OpeningTimes.roadStart;

  void _paintSky(Canvas canvas, Rect visible, double time) {
    canvas.drawRect(visible, Paint()..color = AppColors.primarySoft);
    canvas.oval(210, 330, 430, 430, Colors.white.withValues(alpha: 0.55));
    _cloud(canvas, 82 + time * 3, 128, 0.72);
    _cloud(canvas, 322 - time * 3, 196, 0.5);

    final hills = Path()
      ..moveTo(visible.left - 1, 700)
      ..lineTo(visible.left - 1, 470)
      ..lineTo(-10, 470)
      ..cubicTo(60, 372, 150, 372, 232, 424)
      ..cubicTo(314, 476, 352, 400, 400, 366)
      ..lineTo(math.max(400, visible.right + 1), 366)
      ..lineTo(math.max(400, visible.right + 1), 700)
      ..close();
    canvas.drawPath(hills, Paint()..color = _farHill);
  }

  void _cloud(Canvas canvas, double x, double y, double scale) {
    canvas.placed(x, y, scale: scale, () {
      canvas
        ..oval(0, 0, 150, 54, Colors.white)
        ..oval(-34, -20, 70, 60, Colors.white)
        ..oval(24, -28, 84, 76, Colors.white);
    });
  }

  void _paintGround(Canvas canvas, Rect visible) {
    _hill(canvas, visible, 0, AppColors.rewardRing);
    _hill(canvas, visible, 16, _sandLight);
  }

  void _hill(Canvas canvas, Rect visible, double below, Color color) {
    final bottom = visible.bottom + 1;
    final path = Path()..moveTo(visible.left - 10, bottom);
    for (var x = visible.left - 10; x <= visible.right + 10; x += 10) {
      path.lineTo(x, OpeningRoad.groundAt(x) + below);
    }
    path
      ..lineTo(visible.right + 10, bottom)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  /// The first time: the steps come alone, one after the other.
  void _paintSteps(Canvas canvas, double time) {
    const home = OpeningRoad.homeStone;
    for (var stone = home; stone < OpeningRoad.stoneCount; stone++) {
      final appears = stone == home ? 0.2 : OpeningTimes.stepAppears(stone);
      final length = stone == home ? 0.3 : 0.42;
      _stoneAt(canvas, stone, popOut(part(time, appears, appears + length)));
    }
    if (_hasLanded(time)) _print(canvas, home);
    for (var stone = home + 1; stone < OpeningRoad.stoneCount; stone++) {
      final appears = OpeningTimes.stepAppears(stone);
      final share = easeOut(part(time, appears + 0.32, appears + 0.6));
      // It comes down on the stone, like a foot.
      _print(canvas, stone, scale: mix(1.5, 1, share), opacity: share);
    }
  }

  void _paintWalkedStones(Canvas canvas, double time) {
    double footDown(int stone) =>
        OpeningTimes.walkStart + (stone - 1) * OpeningTimes.stepTime;

    for (var stone = 0; stone < OpeningRoad.stoneCount; stone++) {
      final isHome = stone == OpeningRoad.homeStone;
      final appears = isHome ? 0.2 : math.max(0.02, footDown(stone) - 0.62);
      final length = isHome ? 0.3 : 0.42;
      _stoneAt(canvas, stone, popOut(part(time, appears, appears + length)));
    }
    if (_hasLanded(time)) _print(canvas, OpeningRoad.homeStone);
    for (var stone = 1; stone < OpeningRoad.lastStone; stone++) {
      if (stone == OpeningRoad.homeStone) continue;
      final footLeaves = footDown(stone) + OpeningTimes.stepTime * 1.1;
      final share = part(time, footLeaves, footLeaves + 0.35);
      if (share > 0) _print(canvas, stone, scale: popOut(share));
    }
  }

  void _stoneAt(Canvas canvas, int stone, double size) {
    if (size <= 0) return;
    // The last one holds both feet.
    final isLast = stone == OpeningRoad.lastStone;
    final width = isLast ? 78.0 : 45.0;
    final x = OpeningRoad.stoneX(stone) + (isLast ? 3 : -3);
    final y = OpeningRoad.groundAt(OpeningRoad.stoneX(stone));
    canvas
      ..oval(x, y + 9, (width + 12) * size, 24 * size, _sandShade)
      ..oval(
        x,
        y + mix(12, 4, size),
        width * size,
        20 * size,
        AppColors.primaryDark,
      )
      ..oval(x, y + mix(10, -1, size), width * size, 18 * size, _stone);
  }

  void _skyStar(Canvas canvas, double time) {
    canvas.star(
      WalkingChild.starInSky.dx,
      WalkingChild.starInSky.dy,
      AppColors.secondary,
      scale: WalkingChild.starScale,
      turn: WalkingChild.starTurn(time),
    );
  }

  /// The star comes down and waits over the last stone.
  void _paintRestingStar(Canvas canvas, double time) {
    if (!_hasLanded(time)) return;
    final end = OpeningTimes.stepsEnd;
    final share = easeInOut(part(time, end - 0.2, end + 0.7));
    const sky = WalkingChild.starInSky;
    canvas.star(
      mix(sky.dx, OpeningRoad.stoneX(OpeningRoad.lastStone) + 3, share),
      mix(sky.dy, 372, share) -
          math.sin(share * math.pi) * 16 +
          math.sin(time * 2) * 3 * share,
      AppColors.secondary,
      scale: mix(WalkingChild.starScale, 4, share),
      turn: WalkingChild.starTurn(time),
    );
  }

  // ---------- the footprint

  Offset _printOn(int stone) {
    final x = OpeningRoad.stoneX(stone);
    final shift = stone == OpeningRoad.lastStone ? 2.0 : -4.0;
    return Offset(x + shift, OpeningRoad.groundAt(x) - 1);
  }

  void _print(
    Canvas canvas,
    int stone, {
    double scale = 1,
    double opacity = 1,
  }) {
    if (opacity <= 0) return;
    final size = stone == OpeningRoad.lastStone && gender == null ? 0.2 : 0.15;
    _sole(
      canvas,
      _printOn(stone),
      scale: size * scale,
      turn: -90,
      flatness: 0.62,
      color: AppColors.rewardSoft.withValues(alpha: opacity),
    );
  }

  static const String _soleFront =
      'M100 14C131 14 146 42 142 80C140 99 134 110 131 122C112 129 90 128 73 '
      '121C70 109 60 98 58 80C55 42 70 14 100 14Z';
  static const String _soleHeel =
      'M74 138C91 145 112 145 129 138C133 168 122 188 101 188C80 188 71 171 74 '
      '138Z';

  /// A shoe print. A [flatness] under 1 lays it down on the ground.
  void _sole(
    Canvas canvas,
    Offset center, {
    required double scale,
    required double turn,
    double flatness = 1,
    bool isMirrored = false,
    Color color = AppColors.rewardSoft,
  }) {
    canvas.placed(
      center.dx,
      center.dy,
      scale: scale,
      scaleY: scale * flatness,
      () {
        canvas.placed(
          0,
          0,
          turn: turn,
          scale: isMirrored ? -1 : 1,
          scaleY: 1,
          () {
            canvas
              ..translate(-100, -101)
              ..fill(_soleFront, color)
              ..fill(_soleHeel, color);
          },
        );
      },
    );
  }

  @override
  bool shouldRepaint(covariant OpeningPainter oldDelegate) {
    return gender != oldDelegate.gender || seconds != oldDelegate.seconds;
  }
}
