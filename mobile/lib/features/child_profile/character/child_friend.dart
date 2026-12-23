import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../current_child.dart';
import '../models/child_profile.dart';
import 'child_figure.dart';
import 'child_pose.dart';

/// The child's friend in the app, standing: a boy for a boy and a girl for a
/// girl. Drawn in code, so it stays sharp at any size.
class ChildFriend extends StatelessWidget {
  const ChildFriend({
    super.key,
    required this.height,
    this.gender,
    this.pose = ChildPose.standing,
  });

  final double height;

  /// Leave empty for the child who uses the app now.
  final ChildGender? gender;
  final ChildPose pose;

  /// The width of the picture for each unit of its height.
  static const double _widthShare = 0.72;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: height * _widthShare,
      height: height,
      child: _FriendPicture(gender: gender, pose: pose, isWhole: true),
    );
  }
}

/// The face of the child's friend in a white circle, for small places like
/// the side of a speech bubble.
class ChildFriendFace extends StatelessWidget {
  const ChildFriendFace({super.key, required this.size, this.hasRing = true});

  final double size;

  /// Turn off when the place around it is a circle already.
  final bool hasRing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: AppColors.card,
        shape: BoxShape.circle,
      ),
      foregroundDecoration: hasRing
          ? BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryRing, width: 1.5),
            )
          : null,
      child: const _FriendPicture(pose: ChildPose.standing, isWhole: false),
    );
  }
}

class _FriendPicture extends StatelessWidget {
  const _FriendPicture({
    this.gender,
    required this.pose,
    required this.isWhole,
  });

  final ChildGender? gender;
  final ChildPose pose;
  final bool isWhole;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ValueListenableBuilder(
        valueListenable: CurrentChild.instance,
        builder: (context, profile, _) => CustomPaint(
          painter: _FriendPainter(
            gender: gender ?? profile?.gender ?? ChildGender.boy,
            pose: pose,
            isWhole: isWhole,
          ),
        ),
      ),
    );
  }
}

class _FriendPainter extends CustomPainter {
  const _FriendPainter({
    required this.gender,
    required this.pose,
    required this.isWhole,
  });

  final ChildGender gender;
  final ChildPose pose;
  final bool isWhole;

  // The parts of the figure that are shown, seen from the hip.
  static const Rect _wholeFigure = Rect.fromLTWH(-68, -122, 138, 192);
  static const Rect _face = Rect.fromLTWH(-49, -127, 104, 104);

  @override
  void paint(Canvas canvas, Size size) {
    final part = isWhole ? _wholeFigure : _face;
    canvas
      ..scale(size.height / part.height)
      ..translate(-part.left, -part.top);
    ChildFigure(gender).paint(canvas, pose);
  }

  @override
  bool shouldRepaint(covariant _FriendPainter oldDelegate) {
    return gender != oldDelegate.gender ||
        pose != oldDelegate.pose ||
        isWhole != oldDelegate.isWhole;
  }
}
