import 'dart:ui';

import '../../../core/child/child_gender.dart';
import 'character_colors.dart';
import 'child_hair.dart';
import 'child_pose.dart';
import 'drawing.dart';

const String _face =
    'M41 92C41 99 38 104 38 112C38 142 62 169 98 169C134 169 158 146 160 110'
    'C162 70 138 46 100 46C64 46 42 64 41 92Z';

/// The head of the boy or the girl, turned three quarters towards us. It is
/// drawn on a 200 x 200 board, with the neck at (108, 168).
void paintChildHead(Canvas canvas, ChildGender gender, ChildPose pose) {
  paintBackHair(canvas, gender, pose.hairSwing);
  _paintSkin(canvas);
  _paintEye(canvas, pose, x: 63, width: 15, shine: 2.5);
  _paintEye(canvas, pose, x: 101, width: 18, shine: 3);
  _paintBrows(canvas, pose);
  _paintNoseAndFreckles(canvas);
  _paintMouth(canvas, pose.smile);
  paintFrontHair(canvas, gender, pose.hairSwing);
  _paintEar(canvas);
  if (gender == ChildGender.girl) _paintGirlDetails(canvas, pose);
}

void _paintSkin(Canvas canvas) {
  canvas.fill(_face, CharacterColors.skin);
  canvas.clippedTo(svgPath(_face), () {
    canvas
      ..fill(
        'M170 90C160 130 140 156 92 162C70 164 60 160 54 154L70 190H180Z',
        CharacterColors.skinShade.withValues(alpha: 0.55),
      )
      // The shadow of the fringe.
      ..fill(
        'M34 70C60 88 88 88 104 80C116 86 130 92 142 112L166 104L150 40H40Z',
        CharacterColors.skinShade.withValues(alpha: 0.7),
      )
      ..oval(52, 136, 25, 16, CharacterColors.blush)
      ..oval(117, 138, 28, 17, CharacterColors.blush);
  });
}

void _paintEye(
  Canvas canvas,
  ChildPose pose, {
  required double x,
  required double width,
  required double shine,
}) {
  if (pose.isLaughing) {
    final arc = Path()
      ..moveTo(x - width * 0.62, 114)
      ..quadraticBezierTo(x, 100, x + width * 0.62, 114);
    canvas.linePath(arc, CharacterColors.hairDark, 5);
    return;
  }

  final open = pose.eyesOpen;
  canvas.placed(x, 113, scale: 1.18, scaleY: 1.16 * open, () {
    canvas
      ..oval(0, 0, width + 3, 25, CharacterColors.white)
      ..oval(-1.5, 1, width - 2, 22, CharacterColors.hairDark)
      ..oval(-1.5, 4, width - 6, 13, CharacterColors.hairLight)
      ..oval(-1.5, 1, width * 0.42, 12, CharacterColors.pupil)
      ..oval(shine, -5.5, 6, 7.5, CharacterColors.white)
      ..oval(-4.5, 6.5, 3, 3.6, CharacterColors.white);
  });
  final lid = Path()
    ..moveTo(x - width * 0.68, 113 - 9 * open)
    ..quadraticBezierTo(x, 113 - 23 * open, x + width * 0.68, 113 - 9 * open);
  canvas.linePath(lid, CharacterColors.hairDark, 3.6);
}

void _paintBrows(Canvas canvas, ChildPose pose) {
  // A bigger smile lifts them a little.
  final lift = -1.5 * pose.smile - (pose.isLaughing ? 3 : 0);
  canvas.placed(0, lift, () {
    canvas
      ..line('M51 90Q58 82 70 82', CharacterColors.hair, 5)
      ..line('M90 81Q104 78 115 88', CharacterColors.hair, 5);
  });
}

void _paintNoseAndFreckles(Canvas canvas) {
  canvas.line('M78 124Q72 130 80 132', CharacterColors.skinLine, 4);
  for (final (x, y) in const [
    (48.0, 130.0),
    (56.0, 134.0),
    (111.0, 132.0),
    (119.0, 135.0),
    (126.0, 131.0),
  ]) {
    canvas.oval(x, y, 2.6, 2.6, CharacterColors.skinLine);
  }
}

void _paintMouth(Canvas canvas, double smile) {
  const openAfter = 0.55;
  if (smile <= openAfter) {
    final lips = Path()
      ..moveTo(64, 142)
      ..quadraticBezierTo(79, 150 + 6 * smile, 95, 140 - 2 * smile);
    canvas.linePath(lips, CharacterColors.lips, 4.4);
    return;
  }

  final bottom = 146 + 13 * smile;
  final mouth = Path()
    ..moveTo(62, 139)
    ..quadraticBezierTo(80, 146, 98, 138)
    ..quadraticBezierTo(97, bottom, 80, bottom)
    ..quadraticBezierTo(64, bottom - smile, 62, 139);
  canvas.clippedTo(mouth, () {
    canvas
      ..drawPaint(Paint()..color = CharacterColors.mouth)
      ..oval(80, 164, 28, 18, CharacterColors.tongue)
      // The teeth.
      ..fill('M58 134H102V143Q80 151 58 144Z', CharacterColors.white);
  });
  canvas.line(
    'M59 138Q61 140 62 139M98 138Q100 139 101 136',
    CharacterColors.skinLine,
    3,
  );
}

void _paintEar(Canvas canvas) {
  canvas
    ..oval(155, 120, 25, 32, CharacterColors.skin)
    ..oval(156, 121, 14, 20, CharacterColors.skinShade)
    ..line('M150 113Q160 113 156 124', CharacterColors.skinLine, 3.4)
    ..fill(
      'M144 100C150 106 158 106 166 102L160 92H146Z',
      CharacterColors.hair,
    );
}

void _paintGirlDetails(Canvas canvas, ChildPose pose) {
  canvas
    ..fill(
      'M145 96C150 112 149 130 142 144C156 136 160 118 157 100Z',
      CharacterColors.hair,
    )
    ..oval(159, 138, 6.5, 6.5, CharacterColors.gold);
  // The lashes show only while the eyes are open.
  if (pose.isLaughing || pose.eyesOpen < 0.6) return;
  canvas.line(
    'M52 106L45 104.5M53 102L47 98M115 105L122 104M113 101L119 97',
    CharacterColors.hairDark,
    2.6,
  );
}
