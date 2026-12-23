import 'dart:math' as math;
import 'dart:ui';

import '../../../core/child/child_gender.dart';
import 'character_colors.dart';
import 'child_clothes.dart';
import 'child_head.dart';
import 'child_pose.dart';
import 'drawing.dart';

/// The boy or the girl from head to shoes, with the hip at the zero point.
/// The figure goes from about 122 above it to 66 below it.
class ChildFigure {
  const ChildFigure(this.gender);

  final ChildGender gender;

  /// From the hip to the ground when standing.
  static const double hipHeight = 66.4;

  /// The thigh, and the shin below the knee.
  static const double _boneLength = 29;

  bool get _isGirl => gender == ChildGender.girl;

  void paint(Canvas canvas, ChildPose pose) {
    void upperBody(VoidCallback content) {
      canvas.placed(0, pose.breath, turn: pose.lean, content);
    }

    upperBody(() => _paintArm(canvas, pose.farArm, isFar: true));
    _paintLeg(canvas, pose.farFoot, isFar: true);
    _paintLeg(canvas, pose.nearFoot, isFar: false);
    upperBody(() {
      paintClothes(canvas, gender);
      paintHead(canvas, pose);
      if (pose.star case final star?) {
        canvas.star(
          star.center.dx,
          star.center.dy,
          CharacterColors.gold,
          scale: star.scale,
          turn: star.turn,
        );
      }
      _paintArm(canvas, pose.nearArm, isFar: false);
    });
  }

  void paintHead(Canvas canvas, ChildPose pose) {
    canvas.placed(-44.5, -122, scale: 0.43, () {
      canvas.turnedAround(108, 168, pose.headTurn, () {
        paintChildHead(canvas, gender, pose);
      });
    });
  }

  void _paintLeg(Canvas canvas, FootPose foot, {required bool isFar}) {
    // Two bones from the hip to the ankle, with the knee in front.
    final reach = math.min(2 * _boneLength - 0.3, foot.ankle.distance);
    final direction = foot.ankle.direction;
    final kneeAngle = math.acos(reach / (2 * _boneLength));
    final knee = Offset.fromDirection(direction + kneeAngle, _boneLength);
    final ankle = Offset.fromDirection(direction, reach);

    canvas.linePath(
      Path()
        ..moveTo(ankle.dx, ankle.dy - 6)
        ..lineTo(ankle.dx, ankle.dy + 2),
      isFar ? CharacterColors.skinLine : CharacterColors.skinShade,
      9,
    );
    canvas.placed(ankle.dx, ankle.dy, turn: foot.turn, () {
      _paintShoe(canvas, isFar: isFar);
    });

    final cloth = isFar
        ? CharacterColors.tealDarkest
        : CharacterColors.tealDark;
    void bone(Offset from, Offset to, double width) {
      canvas.linePath(
        Path()
          ..moveTo(from.dx, from.dy)
          ..lineTo(to.dx, to.dy),
        cloth,
        width,
      );
    }

    Offset onShin(double share) => Offset.lerp(knee, ankle, share)!;
    bone(const Offset(0, -2), knee, 18);
    bone(knee, onShin(0.72), 16);
    bone(onShin(0.62), onShin(0.66), 17);

    // The rolled end of the trousers.
    final cuff = onShin(0.8);
    final shinTurn = (ankle - knee).direction * 180 / math.pi - 90;
    canvas.placed(cuff.dx, cuff.dy, turn: shinTurn, () {
      canvas.roundedBox(
        const Rect.fromLTWH(-9.5, -3.5, 19, 7.5),
        3.2,
        _cuffColor(isFar: isFar),
      );
    });
  }

  Color _cuffColor({required bool isFar}) {
    if (_isGirl) {
      return isFar ? CharacterColors.sandShade : CharacterColors.sand;
    }
    return isFar ? const Color(0xFF2C626B) : CharacterColors.tealSoft;
  }

  void _paintShoe(Canvas canvas, {required bool isFar}) {
    final white = isFar ? CharacterColors.whiteFar : CharacterColors.white;
    canvas
      ..fill(
        'M-23 7C-24-1-15-4-9-8C-8-9-8-11-8-13H8C9-9 11-7 11 7Z',
        isFar ? CharacterColors.goldDark : CharacterColors.gold,
      )
      ..fill('M-23 7C-24 1-20-2-15-4C-13-1-12 3-12 7Z', white)
      ..roundedBox(const Rect.fromLTWH(-24, 5, 36, 5.5), 2.7, white)
      ..line('M-10-4L-6-1M-7-7L-3-4', white, 2.2)
      ..line(
        'M-24 8.2H12',
        isFar ? CharacterColors.shoeSoleFar : CharacterColors.shoeSole,
        1.4,
      )
      ..fill(
        'M3-13H9C10-9 11-6 11-3H5Z',
        isFar ? CharacterColors.goldDarkest : CharacterColors.goldDark,
      );
  }

  void _paintArm(Canvas canvas, ArmPose arm, {required bool isFar}) {
    final sleeve = _sleeveColor(isFar: isFar);
    final skin = isFar ? CharacterColors.skinShade : CharacterColors.skin;

    canvas.placed(isFar ? -3 : 5, -40, turn: arm.swing, () {
      if (!isFar) {
        // A thin shade around the arm keeps it apart from the body.
        final shade = _isGirl
            ? CharacterColors.sandShade
            : CharacterColors.tealShade;
        canvas.line('M1 2V17', shade, _isGirl ? 16.5 : 17);
      }
      canvas.line('M0 0V18', sleeve, 15);
      if (!isFar && !_isGirl) {
        canvas
          ..line('M-6.4 3H6.4', CharacterColors.cream, 3.2)
          ..line('M-6.4 7.6H6.4', CharacterColors.gold, 2.6);
      }
      canvas.placed(0, 18, turn: arm.bend, () {
        canvas
          ..line('M0 0V9', sleeve, 14)
          ..oval(-4.6, 17, 5, 8.5, skin, turn: 38)
          ..oval(0, 20, 12, 13.5, skin);
        if (!isFar) {
          canvas.line(
            'M1.5 25.5V22.5M4.4 24.4V21.8',
            CharacterColors.skinShade,
            1.4,
          );
        }
        canvas.roundedBox(
          const Rect.fromLTWH(-7.4, 9.5, 14.8, 6.4),
          3,
          _wristColor(isFar: isFar),
        );
      });
    });
  }

  Color _sleeveColor({required bool isFar}) {
    if (_isGirl) {
      return isFar ? CharacterColors.sandShade : CharacterColors.sand;
    }
    return isFar ? CharacterColors.tealDark : CharacterColors.teal;
  }

  Color _wristColor({required bool isFar}) {
    if (_isGirl) {
      return isFar ? CharacterColors.goldDarkest : CharacterColors.goldDark;
    }
    return isFar ? CharacterColors.tealDarkest : CharacterColors.tealDark;
  }
}
