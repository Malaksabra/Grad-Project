import 'dart:math' as math;
import 'dart:ui';

import '../../core/child/child_gender.dart';
import '../child_profile/character/child_figure.dart';
import '../child_profile/character/child_pose.dart';
import 'easing.dart';
import 'opening_road.dart';

/// The child who walks up the road, stops, and takes the star in both hands.
class WalkingChild {
  const WalkingChild(this.gender);

  final ChildGender gender;

  /// How big the figure is on the board of the opening.
  static const double scale = 1.44;

  /// Where the star waits in the sky, and its scale there.
  static const Offset starInSky = Offset(86, 250);
  static const double starScale = 2.9;

  static double starTurn(double time) => math.sin(time * 1.7) * 6;

  void paint(Canvas canvas, double time) {
    final gait = Gait.at(time);
    final walking = 1 - gait.stopped;
    final bounce = 2 * math.sin(gait.stepShare * math.pi) * walking;
    final hip = Offset(
      gait.hip.dx,
      gait.hip.dy - scale * (61 + bounce + 5.4 * gait.stopped),
    );

    canvas
      ..save()
      ..translate(hip.dx, hip.dy)
      ..scale(scale);
    ChildFigure(gender).paint(canvas, _poseAt(time, gait, hip));
    canvas.restore();
  }

  ChildPose _poseAt(double time, Gait gait, Offset hip) {
    const end = OpeningTimes.walkEnd;
    final walking = 1 - gait.stopped;
    final step = gait.stepShare * math.pi;
    final armSwing = math.cos(step) * gait.swingSign * 27 * walking;
    final reach = easeInOut(part(time, end + 0.05, end + 0.65));
    final hasStar = easeInOut(part(time, end + 1.1, end + 1.5));
    final isLaughing = hasStar > 0.5;

    FootPose foot(int index) {
      final ground = (gait.feet[index] - hip) / scale;
      return (
        // The ankle is above the sole and a little behind the toes.
        ankle: ground + const Offset(3, -10),
        turn: gait.footTurns[index],
      );
    }

    return ChildPose(
      nearFoot: foot(0),
      farFoot: foot(1),
      nearArm: (swing: mix(armSwing, 20, reach), bend: mix(20, 72, reach)),
      farArm: (swing: mix(-armSwing, 50, reach), bend: mix(24, 48, reach)),
      lean: -3 * walking - 1.5 * hasStar,
      breath: math.sin(time * 2.2) * 0.6 * part(time, end, end + 0.5),
      headTurn: math.sin(step * 2) * 1.5 * walking - reach * 3 - hasStar * 3,
      hairSwing: math.sin(step * 2 + 1) * 1.6 * walking,
      eyesOpen: _eyesOpen(time),
      smile: mix(0.4, 1, part(time, end + 0.8, end + 1.3)),
      isLaughing: isLaughing,
      star: time < end ? null : _star(time, hip),
    );
  }

  /// The star comes down from the sky into the hands.
  HeldStar _star(double time, Offset hip) {
    const end = OpeningTimes.walkEnd;
    final share = easeInOut(part(time, end + 0.3, end + 1.25));
    final inSky = (starInSky - hip) / scale;
    return (
      center: Offset(
        mix(inSky.dx, -32, share),
        mix(inSky.dy, -23, share) - math.sin(share * math.pi) * 8,
      ),
      scale: mix(starScale / scale, 1.95, share),
      turn: mix(starTurn(time), -8, share),
    );
  }

  /// One quick blink every few seconds.
  static double _eyesOpen(double time) {
    final moment = (time + 0.7) % 3.3;
    return moment < 0.16 ? math.max(0.12, (moment - 0.08).abs() / 0.08) : 1;
  }
}
