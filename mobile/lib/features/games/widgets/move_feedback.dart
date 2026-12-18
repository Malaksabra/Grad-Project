import 'dart:math';

import 'package:flutter/material.dart';

import '../games_colors.dart';
import '../games_styles.dart';
import '../games_texts.dart';

/// What the child sees right after a move.
enum MoveFeedbackKind {
  /// A good move: balloons fly up and pop.
  good,

  /// A move that did not help: a small friendly "try again" bubble.
  tryAgain,
}

/// Tells the [MoveFeedbackOverlay] of a game to show a reaction to the
/// child's last move. The game screen owns one and calls [good] or
/// [tryAgain] after each move.
class MoveFeedback extends ChangeNotifier {
  MoveFeedbackKind? _kind;
  int _count = 0;

  /// The last reaction, or null before the first one.
  MoveFeedbackKind? get kind => _kind;

  /// Goes up by one with every reaction, so the same one can play again.
  int get count => _count;

  void good() => _show(MoveFeedbackKind.good);

  void tryAgain() => _show(MoveFeedbackKind.tryAgain);

  /// Hides any reaction, for example when a new round starts.
  void clear() {
    if (_kind == null) return;
    _kind = null;
    _count++;
    notifyListeners();
  }

  void _show(MoveFeedbackKind kind) {
    _kind = kind;
    _count++;
    notifyListeners();
  }
}

/// Plays the reactions of a [MoveFeedback] over the game board. It never
/// takes the child's taps: they go through to the board.
class MoveFeedbackOverlay extends StatefulWidget {
  const MoveFeedbackOverlay({super.key, required this.feedback});

  final MoveFeedback feedback;

  /// How long one reaction stays on the screen.
  static const Duration duration = Duration(milliseconds: 1500);

  @override
  State<MoveFeedbackOverlay> createState() => _MoveFeedbackOverlayState();
}

class _MoveFeedbackOverlayState extends State<MoveFeedbackOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: MoveFeedbackOverlay.duration,
  );
  MoveFeedbackKind? _kind;
  int _seed = 0;

  @override
  void initState() {
    super.initState();
    widget.feedback.addListener(_onFeedback);
  }

  @override
  void didUpdateWidget(MoveFeedbackOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.feedback != widget.feedback) {
      oldWidget.feedback.removeListener(_onFeedback);
      widget.feedback.addListener(_onFeedback);
    }
  }

  @override
  void dispose() {
    widget.feedback.removeListener(_onFeedback);
    _animation.dispose();
    super.dispose();
  }

  void _onFeedback() {
    setState(() {
      _kind = widget.feedback.kind;
      _seed = widget.feedback.count;
    });
    if (_kind == null) {
      _animation.reset();
    } else {
      _animation.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final kind = _kind;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, _) {
          if (kind == null || _animation.isDismissed) {
            return const SizedBox.expand();
          }
          if (_animation.isCompleted) return const SizedBox.expand();
          return switch (kind) {
            MoveFeedbackKind.good => Semantics(
              liveRegion: true,
              label: GamesTexts.feedbackGood,
              child: CustomPaint(
                key: const ValueKey('feedback_balloons'),
                size: Size.infinite,
                painter: _BalloonsPainter(_animation.value, _seed),
              ),
            ),
            MoveFeedbackKind.tryAgain => _TryAgainBubble(
              key: const ValueKey('feedback_try_again'),
              progress: _animation.value,
            ),
          };
        },
      ),
    );
  }
}

/// A friendly face with "معلش! جرّب تاني" that pops in, wobbles a little, and
/// fades away.
class _TryAgainBubble extends StatelessWidget {
  const _TryAgainBubble({super.key, required this.progress});

  /// From 0 to 1 over [MoveFeedbackOverlay.duration].
  final double progress;

  @override
  Widget build(BuildContext context) {
    // Pops in during the first quarter, fades out during the last quarter.
    final scaleIn = Curves.elasticOut.transform((progress / 0.3).clamp(0, 1));
    final opacity = progress < 0.75 ? 1.0 : 1 - (progress - 0.75) / 0.25;
    final wobble = sin(progress * pi * 6) * 0.06 * (1 - progress);

    return Center(
      child: Opacity(
        opacity: opacity.clamp(0, 1),
        child: Transform.rotate(
          angle: wobble,
          child: Transform.scale(
            scale: 0.4 + 0.6 * scaleIn,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFFF5A623), width: 3),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Semantics(
                liveRegion: true,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.sentiment_satisfied_alt_rounded,
                      size: 44,
                      color: Color(0xFFF5A623),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      GamesTexts.feedbackTryAgain,
                      style: GamesStyles.display(
                        size: 22,
                        color: const Color(0xFF7A4A10),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Colored balloons that fly up from the bottom of the board, each one
/// popping into small pieces near the top.
class _BalloonsPainter extends CustomPainter {
  _BalloonsPainter(this.progress, int seed) : _balloons = _make(seed);

  /// From 0 to 1 over [MoveFeedbackOverlay.duration].
  final double progress;
  final List<_Balloon> _balloons;

  static const List<Color> _colors = [
    Color(0xFFFF5C7A),
    Color(0xFFFFC93C),
    Color(0xFF4FC3F7),
    Color(0xFF66D18F),
    Color(0xFFB085F5),
    Color(0xFFFF9F45),
  ];

  // How much of the time a balloon flies before it pops, and how long the
  // pop lasts.
  static const double _flight = 0.55;
  static const double _pop = 0.25;

  static List<_Balloon> _make(int seed) {
    final random = Random(seed);
    const count = 6;
    return [
      for (var i = 0; i < count; i++)
        _Balloon(
          x: (i + 0.5) / count + (random.nextDouble() - 0.5) * 0.08,
          popAt: 0.18 + random.nextDouble() * 0.3,
          delay: random.nextDouble() * 0.2,
          color: _colors[(i + seed) % _colors.length],
          sway: random.nextDouble() * 2 * pi,
        ),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final radius = min(size.width, size.height) * 0.075;
    for (final balloon in _balloons) {
      final t = (progress - balloon.delay) / (_flight + _pop);
      if (t <= 0 || t >= 1) continue;
      final flightPart = _flight / (_flight + _pop);
      final x =
          balloon.x * size.width +
          sin(t * pi * 3 + balloon.sway) * radius * 0.4;
      final topY = balloon.popAt * size.height;
      final startY = size.height + radius * 2;

      if (t < flightPart) {
        final f = Curves.easeOut.transform(t / flightPart);
        final y = startY + (topY - startY) * f;
        _paintBalloon(canvas, Offset(x, y), radius, balloon.color);
      } else {
        final p = (t - flightPart) / (1 - flightPart);
        _paintPop(canvas, Offset(x, topY), radius, balloon.color, p);
      }
    }
  }

  void _paintBalloon(Canvas canvas, Offset center, double r, Color color) {
    final body = Rect.fromCenter(center: center, width: r * 1.7, height: r * 2);
    // The string.
    final string = Paint()
      ..color = const Color(0x8822304A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..moveTo(center.dx, body.bottom + r * 0.15)
      ..quadraticBezierTo(
        center.dx - r * 0.25,
        body.bottom + r * 0.8,
        center.dx + r * 0.1,
        body.bottom + r * 1.6,
      );
    canvas.drawPath(path, string);
    // The knot.
    final knot = Path()
      ..moveTo(center.dx - r * 0.15, body.bottom + r * 0.2)
      ..lineTo(center.dx + r * 0.15, body.bottom + r * 0.2)
      ..lineTo(center.dx, body.bottom - r * 0.05)
      ..close();
    canvas.drawPath(knot, Paint()..color = color);
    // The body and its shine.
    canvas.drawOval(body, Paint()..color = color);
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(-r * 0.35, -r * 0.45),
        width: r * 0.35,
        height: r * 0.55,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.55),
    );
  }

  void _paintPop(
    Canvas canvas,
    Offset center,
    double r,
    Color color,
    double p,
  ) {
    final fade = (1 - p).clamp(0.0, 1.0);
    final pieces = Paint()..color = color.withValues(alpha: fade);
    final lines = Paint()
      ..color = GamesColors.star.withValues(alpha: fade)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    const count = 10;
    for (var i = 0; i < count; i++) {
      final angle = i * 2 * pi / count;
      final direction = Offset(cos(angle), sin(angle));
      final distance = r * (0.6 + 1.6 * Curves.easeOut.transform(p));
      canvas.drawCircle(center + direction * distance, r * 0.18 * fade, pieces);
      if (i.isEven) {
        canvas.drawLine(
          center + direction * (distance * 0.45),
          center + direction * (distance * 0.75),
          lines,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BalloonsPainter old) => old.progress != progress;
}

class _Balloon {
  const _Balloon({
    required this.x,
    required this.popAt,
    required this.delay,
    required this.color,
    required this.sway,
  });

  /// Where it flies, from 0 (left) to 1 (right) of the board.
  final double x;

  /// How high it pops, from 0 (top) to 1 (bottom) of the board.
  final double popAt;

  /// When it starts, as a part of the whole time.
  final double delay;

  final Color color;

  /// Where its left-right swaying starts.
  final double sway;
}
