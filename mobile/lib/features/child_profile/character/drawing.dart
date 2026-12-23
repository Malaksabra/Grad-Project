import 'dart:math' as math;
import 'dart:ui';

/// Small helpers for the pictures the app draws in code. Shapes are written
/// as SVG paths, and each one is read only once.

const double _radiansPerDegree = math.pi / 180;

final Map<String, Path> _paths = {};
final RegExp _pathPart = RegExp(r'[A-Z]|-?\d*\.?\d+');

/// Reads the SVG path [data]. Only the capital-letter commands M, L, H, V,
/// C, S, Q and Z are known; they are all these pictures need.
Path svgPath(String data) => _paths.putIfAbsent(data, () => _read(data));

Path _read(String data) {
  final parts = _pathPart.allMatches(data).map((match) => match[0]!).toList();
  final path = Path();
  var index = 0;
  var command = '';
  var x = 0.0;
  var y = 0.0;
  // The second handle of the last curve, which S mirrors.
  var handleX = 0.0;
  var handleY = 0.0;

  double next() => double.parse(parts[index++]);

  void curveTo(double x1, double y1) {
    handleX = next();
    handleY = next();
    x = next();
    y = next();
    path.cubicTo(x1, y1, handleX, handleY, x, y);
  }

  while (index < parts.length) {
    // Numbers without a letter repeat the last command.
    if (RegExp('[A-Z]').hasMatch(parts[index])) command = parts[index++];
    switch (command) {
      case 'M':
        path.moveTo(x = next(), y = next());
        command = 'L';
      case 'L':
        path.lineTo(x = next(), y = next());
      case 'H':
        path.lineTo(x = next(), y);
      case 'V':
        path.lineTo(x, y = next());
      case 'C':
        curveTo(next(), next());
      case 'S':
        curveTo(2 * x - handleX, 2 * y - handleY);
      case 'Q':
        path.quadraticBezierTo(next(), next(), x = next(), y = next());
      case 'Z':
        path.close();
      default:
        throw FormatException('Unknown path command "$command"', data);
    }
  }
  return path;
}

extension DrawingCanvas on Canvas {
  void fill(String path, Color color) {
    drawPath(svgPath(path), Paint()..color = color);
  }

  void line(String path, Color color, double width) {
    linePath(svgPath(path), color, width);
  }

  void linePath(Path path, Color color, double width) {
    drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  /// An oval around ([x], [y]), turned by [turn] degrees.
  void oval(
    double x,
    double y,
    double width,
    double height,
    Color color, {
    double turn = 0,
  }) {
    placed(x, y, turn: turn, () {
      drawOval(
        Rect.fromCenter(center: Offset.zero, width: width, height: height),
        Paint()..color = color,
      );
    });
  }

  void roundedBox(Rect rect, double radius, Color color) {
    drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      Paint()..color = color,
    );
  }

  /// Draws [content] with its zero point at ([x], [y]), turned by [turn]
  /// degrees and scaled.
  void placed(
    double x,
    double y,
    VoidCallback content, {
    double turn = 0,
    double scale = 1,
    double? scaleY,
  }) {
    save();
    translate(x, y);
    rotate(turn * _radiansPerDegree);
    this.scale(scale, scaleY ?? scale);
    content();
    restore();
  }

  /// Draws [content] turned by [turn] degrees around ([x], [y]).
  void turnedAround(double x, double y, double turn, VoidCallback content) {
    save();
    translate(x, y);
    rotate(turn * _radiansPerDegree);
    translate(-x, -y);
    content();
    restore();
  }

  void clippedTo(Path path, VoidCallback content) {
    save();
    clipPath(path);
    content();
    restore();
  }

  /// The app's star, about 23 wide at [scale] 1, around ([x], [y]).
  void star(
    double x,
    double y,
    Color color, {
    double scale = 1,
    double turn = 0,
  }) {
    placed(x, y, turn: turn, scale: scale, () {
      fill(_star, color);
      line(_star, color, 1.4);
    });
  }
}

const String _star =
    'M0-10.5C1.2-10.5 2.6-5.2 3.8-4.2S11-3.6 11.4-2.4 6.6 1.6 6.1 3.1 8.2 9.7 '
    '7.2 10.5 1.6 7.6 0 7.6-6.2 11.2-7.2 10.5-5.6 4.6-6.1 3.1-11.8-1.2-11.4-2.4'
    '-5-3.2-3.8-4.2-1.2-10.5 0-10.5Z';
