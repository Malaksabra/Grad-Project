import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/child/child_gender.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../../child_profile/current_child.dart';
import 'child_place.dart';
import 'map_friend_painter.dart';
import 'map_land_painter.dart';
import 'map_layout.dart';
import 'place_art.dart';

/// The child's map: three places that never move and are always open. The
/// child taps one, their friend walks to it, and it opens. Tapping another
/// place on the way changes the way.
class ChildMap extends StatefulWidget {
  const ChildMap({super.key, required this.onArrived});

  final ValueChanged<ChildPlace> onArrived;

  @override
  State<ChildMap> createState() => _ChildMapState();
}

class _ChildMapState extends State<ChildMap>
    with SingleTickerProviderStateMixin {
  static const int _shortestWalk = 500;
  static const int _longestWalk = 1500;
  static const int _millisecondsPerUnit = 3;

  late final AnimationController _progress = AnimationController(vsync: this)
    ..addListener(_step)
    ..addStatusListener(_onStatus);

  late final ValueNotifier<FriendWalk> _walk = ValueNotifier((
    distance: MapLayout.stopOf(ChildPlace.myDay),
    time: null,
    isGoingRight: false,
  ));

  // Where this walk started, and the place it goes to.
  double _from = 0;
  ChildPlace? _goal;

  @override
  void dispose() {
    _progress.dispose();
    _walk.dispose();
    super.dispose();
  }

  void _goTo(ChildPlace place) {
    if (place == _goal) return;
    final from = _walk.value.distance;
    final way = (MapLayout.stopOf(place) - from).abs();
    setState(() => _goal = place);
    if (way < 1 || MediaQuery.disableAnimationsOf(context)) {
      _progress.stop();
      _arrive();
      return;
    }
    _from = from;
    _progress
      ..duration = Duration(
        milliseconds: math.min(
          _longestWalk,
          _shortestWalk + (way * _millisecondsPerUnit).round(),
        ),
      )
      ..forward(from: 0);
  }

  void _step() {
    final goal = _goal;
    if (goal == null) return;
    final to = MapLayout.stopOf(goal);
    final distance = _from + (to - _from) * _progress.value;
    final ahead = MapLayout.onRoad(distance + (to > _from ? 6 : -6));
    final walked = _progress.lastElapsedDuration ?? Duration.zero;
    _walk.value = (
      distance: distance,
      time: walked.inMicroseconds / Duration.microsecondsPerSecond,
      isGoingRight: ahead.dx > MapLayout.onRoad(distance).dx,
    );
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _arrive();
  }

  void _arrive() {
    final place = _goal!;
    _walk.value = (
      distance: MapLayout.stopOf(place),
      time: null,
      isGoingRight: false,
    );
    setState(() => _goal = null);
    // The parents may have opened their lock during the walk.
    if (ModalRoute.of(context)?.isCurrent ?? true) widget.onArrived(place);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final scale = MapLayout.scaleFor(size);
        final origin = MapLayout.originFor(size);
        final stretch = MapLayout.stretchFor(size);
        // The pictures move with their middle.
        const half = Offset(MapLayout.placeSize / 2, MapLayout.placeSize / 2);
        Offset cornerOf(ChildPlace place) =>
            origin +
            (MapLayout.stretched(MapLayout.placeAt(place) + half, stretch) -
                    half) *
                scale;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(painter: MapLandPainter()),
              ),
            ),
            for (final place in ChildPlace.values)
              Positioned(
                // Measured from the picture's own left side.
                left: cornerOf(place).dx,
                top: cornerOf(place).dy,
                width: MapLayout.placeSize * scale,
                child: _PlaceButton(
                  place: place,
                  scale: scale,
                  isChosen: place == _goal,
                  onTap: () => _goTo(place),
                ),
              ),
            Positioned.fill(
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: RepaintBoundary(
                    child: ValueListenableBuilder(
                      valueListenable: CurrentChild.instance,
                      builder: (context, child, _) => CustomPaint(
                        painter: MapFriendPainter(
                          walk: _walk,
                          gender: child?.gender ?? ChildGender.boy,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// One place: its picture with its name on a sign under it.
class _PlaceButton extends StatelessWidget {
  const _PlaceButton({
    required this.place,
    required this.scale,
    required this.isChosen,
    required this.onTap,
  });

  final ChildPlace place;
  final double scale;

  /// Turns warm when the friend is on the way to it.
  final bool isChosen;
  final VoidCallback onTap;

  static const double _nameSize = 26;
  static const double _smallestName = 16;

  /// How far the sign goes up over the picture.
  static const double _signOverlap = 20;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: place.title,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              heightFactor: 1 - _signOverlap / MapLayout.placeSize,
              alignment: Alignment.topCenter,
              child: PlaceArt(place),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 20 * scale,
                vertical: 2 * scale,
              ),
              decoration: BoxDecoration(
                color: isChosen ? AppColors.rewardSoft : AppColors.card,
                borderRadius: BorderRadius.circular(18 * scale),
                border: Border.all(
                  color: isChosen ? AppColors.reward : AppColors.primary,
                  width: 2.5,
                ),
              ),
              child: Text(
                place.title,
                // Bigger letters would cover the next place.
                textScaler: MediaQuery.textScalerOf(
                  context,
                ).clamp(maxScaleFactor: 1.2),
                style: TextStyle(
                  fontFamily: AppFonts.display,
                  fontSize: math.max(_smallestName, _nameSize * scale),
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
