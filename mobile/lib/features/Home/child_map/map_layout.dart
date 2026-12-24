import 'dart:math' as math;
import 'dart:ui';

import '../../child_profile/character/drawing.dart';
import 'child_place.dart';

/// Where everything is on the child's map, on a board 390 wide.
class MapLayout {
  const MapLayout._();

  /// The part of the board that is always on the screen.
  static const Rect board = Rect.fromLTRB(0, 132, 390, 800);

  /// The size of a place's picture.
  static const double placeSize = 190;

  static Offset placeAt(ChildPlace place) => switch (place) {
    // A little inwards, so the parents' tab on the side does not cover it.
    ChildPlace.talking => const Offset(32, 322),
    ChildPlace.myDay => const Offset(186, 518),
    ChildPlace.playing => const Offset(186, 146),
  };

  /// The road passes by the three places. The child walks along it.
  static final Path road = svgPath(
    'M270 716C200 790 60 780 96 680C120 620 250 590 242 516C272 480 270 430 '
    '240 398C214 372 160 372 156 326C158 300 220 318 272 332',
  );

  static final PathMetric _measured = road.computeMetrics().first;

  static final Map<ChildPlace, double> _stops = {
    ChildPlace.talking: _nearest(const Offset(242, 516)),
    ChildPlace.myDay: _nearest(const Offset(112, 742)),
    ChildPlace.playing: _nearest(const Offset(156, 326)),
  };

  /// How far along the road the child stops at [place].
  static double stopOf(ChildPlace place) => _stops[place]!;

  static Offset onRoad(double distance) =>
      _measured.getTangentForOffset(distance)!.position;

  static double _nearest(Offset point) {
    var best = 0.0;
    var smallest = double.infinity;
    for (var along = 0.0; along <= _measured.length; along += 2) {
      final gap = (onRoad(along) - point).distance;
      if (gap < smallest) {
        smallest = gap;
        best = along;
      }
    }
    return best;
  }

  /// How big the board is drawn on a screen of [size].
  static double scaleFor(Size size) =>
      math.min(size.width / board.width, size.height / board.height);

  /// On a tall screen the land gets this much taller, so the places spread
  /// over it. Their pictures keep their shape.
  static double stretchFor(Size size) =>
      (size.height / scaleFor(size) / board.height).clamp(1, _tallest);

  static const double _tallest = 1.24;

  /// Moves [point] with the land when it gets taller by [stretch].
  static Offset stretched(Offset point, double stretch) => Offset(
    point.dx,
    board.center.dy + (point.dy - board.center.dy) * stretch,
  );

  /// Where the board's zero point is on a screen of [size]. The board sits
  /// in the middle of the free space.
  static Offset originFor(Size size) =>
      size.center(Offset.zero) - board.center * scaleFor(size);
}
