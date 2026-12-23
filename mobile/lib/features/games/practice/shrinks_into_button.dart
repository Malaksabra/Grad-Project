import 'dart:ui';

import 'package:flutter/material.dart';

/// Shows [child] over the whole screen when [animation] is 1, and makes it
/// smaller until it disappears inside the button of [buttonKey] when it is 0.
/// So everyone sees where the practice went, and where to find it again.
class ShrinksIntoButton extends StatelessWidget {
  const ShrinksIntoButton({
    super.key,
    required this.animation,
    required this.buttonKey,
    required this.child,
  });

  final Animation<double> animation;
  final GlobalKey buttonKey;
  final Widget child;

  static const Duration duration = Duration(milliseconds: 550);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final open = Curves.easeInOutCubic.transform(animation.value);
        final button = _findButton() ?? (Offset.zero & size);
        final scale = lerpDouble(button.width / size.width, 1, open)!;
        final center = Offset.lerp(
          button.center,
          size.center(Offset.zero),
          open,
        )!;
        return Opacity(
          opacity: (open * 4).clamp(0, 1).toDouble(),
          child: Transform.translate(
            offset: center - size.center(Offset.zero),
            child: Transform.scale(
              scale: scale,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(48 * (1 - open)),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }

  Rect? _findButton() {
    final box = buttonKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }
}
