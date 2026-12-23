import 'dart:math' as math;
import 'dart:ui';

import 'easing.dart';

/// The road of the opening scene, on a board 390 wide. It goes from the
/// right to the left and up to the last stone.
class OpeningRoad {
  const OpeningRoad._();

  static const double _lastX = 180;
  static const double _stepLength = 50;
  static const int stoneCount = 8;

  /// The stone where the footprint of the app's icon lands.
  static const int homeStone = 4;
  static const int lastStone = stoneCount - 1;

  static double stoneX(int stone) => _lastX + _stepLength * (lastStone - stone);

  /// Where the feet land, in order. Both stop on the last stone.
  static Offset landing(int step) {
    final x = step > lastStone ? _lastX + 17 : stoneX(step);
    return Offset(x, groundAt(x));
  }

  /// The height of the ground under [x].
  static double groundAt(double x) {
    if (x > _lastX) {
      return 452 + 92 * math.pow((x - _lastX) / 265, 1.2).toDouble();
    }
    final climb = math.min(1, (_lastX - x) / 210);
    return 452 - 10 * math.sin(climb * math.pi / 2);
  }
}

/// When things happen, in seconds from the moment the road is reached.
class OpeningTimes {
  const OpeningTimes._();

  // The icon grows, then its footprint lands on the road.
  static const double iconGrown = 0.5;
  static const double printLeaves = 0.7;
  static const double printLands = 1.5;

  /// The road's own clock starts here.
  static const double roadStart = 1;

  // The walk, on the road's clock.
  static const double stepTime = 0.42;
  static const double walkStart = 0.3;
  static const double walkEnd = walkStart + 7 * stepTime;

  // Without a child: the steps come one after the other.
  static const double _firstStep = 0.75;
  static const double _betweenSteps = 0.55;
  static double stepAppears(int stone) =>
      _firstStep + (stone - OpeningRoad.homeStone - 1) * _betweenSteps;
  static double get stepsEnd => stepAppears(OpeningRoad.lastStone) + 0.75;

  /// How long the whole scene takes.
  static const double totalWithChild = 6.3;
  static const double totalWithSteps = 5.7;
}

/// Where the hip and both feet are while the child walks.
class Gait {
  const Gait._({
    required this.hip,
    required this.feet,
    required this.footTurns,
    required this.stepShare,
    required this.swingSign,
    required this.stopped,
  });

  factory Gait.at(double time) {
    final walked = ((time - OpeningTimes.walkStart) / OpeningTimes.stepTime)
        .clamp(0.0, 6.9999);
    final step = walked.floor();
    final share = walked - step;
    final movingFoot = step % 2;

    final from = OpeningRoad.landing(step);
    final planted = OpeningRoad.landing(step + 1);
    final to = OpeningRoad.landing(step + 2);

    final eased = easeInOut(math.min(1, share * 1.06));
    final liftHeight = step == 6 ? 12 : 20;
    final moving = Offset(
      mix(from.dx, to.dx, mix(share, eased, 0.6)),
      mix(from.dy, to.dy, share) - math.sin(share * math.pi) * liftHeight,
    );
    final movingTurn = share < 0.5
        ? -38 * math.sin(share * 2 * math.pi)
        : 14 * math.sin((share - 0.5) * 2 * math.pi);

    return Gait._(
      hip: Offset.lerp((from + planted) / 2, (planted + to) / 2, share)!,
      feet: movingFoot == 0 ? [moving, planted] : [planted, moving],
      footTurns: movingFoot == 0 ? [movingTurn, 0] : [0, movingTurn],
      stepShare: share,
      swingSign: movingFoot == 0 ? 1 : -1,
      stopped: part(
        time,
        OpeningTimes.walkEnd - OpeningTimes.stepTime,
        OpeningTimes.walkEnd,
      ),
    );
  }

  /// On the ground, between the feet.
  final Offset hip;

  /// The near foot, then the far one.
  final List<Offset> feet;
  final List<double> footTurns;

  /// How far through one step, from 0 to 1.
  final double stepShare;
  final int swingSign;

  /// Goes from 0 to 1 while the last step ends.
  final double stopped;
}
