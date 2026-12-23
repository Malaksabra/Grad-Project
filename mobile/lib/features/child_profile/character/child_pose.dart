import 'dart:ui';

/// One arm: how far it swings from the shoulder and how much the elbow is
/// bent, in degrees.
typedef ArmPose = ({double swing, double bend});

/// One foot: where its ankle is, seen from the hip, and its turn in degrees.
typedef FootPose = ({Offset ankle, double turn});

/// The star in the child's hands, seen from the hip.
typedef HeldStar = ({Offset center, double scale, double turn});

/// How the child stands at one moment. "Near" is the side towards us.
class ChildPose {
  const ChildPose({
    required this.nearFoot,
    required this.farFoot,
    required this.nearArm,
    required this.farArm,
    this.lean = 0,
    this.breath = 0,
    this.headTurn = 0,
    this.hairSwing = 0,
    this.eyesOpen = 1,
    this.smile = 0.5,
    this.isLaughing = false,
    this.star,
  });

  /// Standing still and smiling at us.
  static const ChildPose standing = ChildPose(
    nearFoot: _nearStanding,
    farFoot: _farStanding,
    nearArm: (swing: 0, bend: 20),
    farArm: (swing: 0, bend: 24),
  );

  /// Happy, with one hand up to say hello.
  static const ChildPose waving = ChildPose(
    nearFoot: _nearStanding,
    farFoot: _farStanding,
    nearArm: (swing: -128, bend: -22),
    farArm: (swing: 0, bend: 24),
    lean: -1.5,
    headTurn: -3,
    smile: 1,
    isLaughing: true,
  );

  static const FootPose _nearStanding = (ankle: Offset(8.9, 56.4), turn: 0);
  static const FootPose _farStanding = (ankle: Offset(-2.9, 56.4), turn: 0);

  final FootPose nearFoot;
  final FootPose farFoot;
  final ArmPose nearArm;
  final ArmPose farArm;

  /// Degrees; less than zero leans forward.
  final double lean;

  /// How much the chest moves up and down.
  final double breath;
  final double headTurn;
  final double hairSwing;

  /// 1 is open and close to 0 is a blink.
  final double eyesOpen;

  /// From 0 to 1. The mouth opens after the middle.
  final double smile;

  /// Laughing closes the eyes into two happy arcs.
  final bool isLaughing;
  final HeldStar? star;
}
