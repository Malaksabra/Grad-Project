import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../child_profile/character/drawing.dart';
import 'easing.dart';

/// The app's name on the opening scene. Its two words come one after the
/// other, then the small Latin name under them.
class AppNameLogo {
  static const double _centerX = 195;
  static const double _gap = 14;

  final List<TextPainter> _words = [
    for (final word in AppConstants.appName.split(' '))
      _text(word, 64, TextDirection.rtl),
  ];
  final TextPainter _latin = _text(
    AppConstants.appNameLatin,
    14.5,
    TextDirection.ltr,
    letterSpacing: 2,
  );

  static TextPainter _text(
    String text,
    double size,
    TextDirection direction, {
    double letterSpacing = 0,
  }) {
    return TextPainter(
      textDirection: direction,
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: AppFonts.display,
          fontWeight: FontWeight.w700,
          fontSize: size,
          height: 1,
          letterSpacing: letterSpacing,
          color: AppColors.primaryDark,
        ),
      ),
    )..layout();
  }

  /// Draws the name [time] seconds after it started, around the height [y].
  void paint(Canvas canvas, double time, {required double y}) {
    final width = _words.fold(
      _gap * (_words.length - 1),
      (sum, word) => sum + word.width,
    );
    // Arabic starts from the right.
    var right = _centerX + width / 2;
    for (final (index, word) in _words.indexed) {
      final start = index * 0.4;
      _pop(
        canvas,
        word,
        Offset(right - word.width / 2, y - 20),
        popOut(part(time, start, start + 0.55)),
      );
      right -= word.width + _gap;
    }
    _pop(
      canvas,
      _latin,
      Offset(_centerX, y + 32),
      time > 0.9 ? 1 : 0,
      opacity: part(time, 0.9, 1.4),
    );
  }

  void _pop(
    Canvas canvas,
    TextPainter text,
    Offset center,
    double size, {
    double? opacity,
  }) {
    if (size <= 0) return;
    final shown = opacity ?? (size * 2).clamp(0.0, 1.0);
    final area = Rect.fromCenter(
      center: center,
      width: text.width * 1.3,
      height: text.height * 1.6,
    );
    if (shown < 1) {
      canvas.saveLayer(
        area,
        Paint()..color = Colors.black.withValues(alpha: shown),
      );
    }
    canvas.placed(center.dx, center.dy, scale: mix(0.7, 1, size), () {
      text.paint(canvas, Offset(-text.width / 2, -text.height / 2));
    });
    if (shown < 1) canvas.restore();
  }
}
