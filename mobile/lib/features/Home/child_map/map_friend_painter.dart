import 'package:flutter/material.dart';

import '../../../core/child/child_gender.dart';
import '../../child_profile/character/child_figure.dart';
import '../../child_profile/character/child_pose.dart';
import '../../opening/opening_road.dart';
import '../../opening/walking_child.dart';
import 'map_layout.dart';

/// The walk of the child's friend on the map, in one value.
typedef FriendWalk = ({
  /// How far along the road.
  double distance,

  /// The seconds since the walk started, or null while standing.
  double? time,
  bool isGoingRight,
});

/// The child's friend on the road of the map.
class MapFriendPainter extends CustomPainter {
  MapFriendPainter({required this.walk, required this.gender})
    : super(repaint: walk);

  final ValueNotifier<FriendWalk> walk;
  final ChildGender gender;

  /// The size next to the child of the opening, who is 1.
  static const double _scale = 0.58;

  // From the hip to the ground, for a figure at scale 1.
  static const double _hipHeight = 66.4;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = MapLayout.scaleFor(size);
    final origin = MapLayout.originFor(size);
    final now = walk.value;
    final feet = MapLayout.stretched(
      MapLayout.onRoad(now.distance),
      MapLayout.stretchFor(size),
    );
    canvas
      ..save()
      ..translate(origin.dx, origin.dy)
      ..scale(scale)
      ..translate(feet.dx, feet.dy)
      // The figure looks to the left.
      ..scale(now.isGoingRight ? -_scale : _scale, _scale);

    final time = now.time;
    if (time == null) {
      canvas
        ..scale(WalkingChild.scale)
        ..translate(0, -_hipHeight);
      ChildFigure(gender).paint(canvas, ChildPose.standing);
    } else {
      // The middle steps of the opening's walk, again and again.
      const loop = OpeningTimes.stepTime * 4;
      final step = OpeningTimes.walkStart + OpeningTimes.stepTime + time % loop;
      final hip = Gait.at(step).hip;
      canvas.translate(-hip.dx, -hip.dy);
      WalkingChild(gender).paint(canvas, step);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant MapFriendPainter oldDelegate) =>
      gender != oldDelegate.gender || walk != oldDelegate.walk;
}
