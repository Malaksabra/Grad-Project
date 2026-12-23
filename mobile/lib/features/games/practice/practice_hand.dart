import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// The hand that shows where to tap. [isPressing] is one tap; [isInviting]
/// makes it tap slowly again and again, waiting for the child.
class PracticeHand extends StatefulWidget {
  const PracticeHand({
    super.key,
    required this.isPressing,
    required this.isInviting,
  });

  final bool isPressing;
  final bool isInviting;

  static const double size = 76;

  /// Where the finger tip is inside the picture.
  static const Offset tip = Offset(size * 0.42, size * 0.2);

  @override
  State<PracticeHand> createState() => _PracticeHandState();
}

class _PracticeHandState extends State<PracticeHand>
    with SingleTickerProviderStateMixin {
  late final AnimationController _invite = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(PracticeHand oldWidget) {
    super.didUpdateWidget(oldWidget);
    _update();
  }

  // The hand stays still when the phone is set to reduce motion.
  void _update() {
    final moves = widget.isInviting && !MediaQuery.disableAnimationsOf(context);
    if (moves && !_invite.isAnimating) {
      _invite.repeat(reverse: true);
    } else if (!moves) {
      _invite.reset();
    }
  }

  @override
  void dispose() {
    _invite.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: widget.isPressing ? 0.8 : 1,
      alignment: const Alignment(-0.16, -0.6),
      duration: const Duration(milliseconds: 180),
      child: ScaleTransition(
        scale: Tween<double>(
          begin: 1,
          end: 0.86,
        ).animate(CurvedAnimation(parent: _invite, curve: Curves.easeInOut)),
        alignment: const Alignment(-0.16, -0.6),
        child: const Icon(
          Icons.touch_app_rounded,
          size: PracticeHand.size,
          color: AppColors.primaryDark,
          // A white edge, so the hand is clear over any picture.
          shadows: [
            Shadow(color: Colors.white, offset: Offset(2, 0)),
            Shadow(color: Colors.white, offset: Offset(-2, 0)),
            Shadow(color: Colors.white, offset: Offset(0, 2)),
            Shadow(color: Colors.white, offset: Offset(0, -2)),
            Shadow(color: Colors.white, blurRadius: 6),
          ],
        ),
      ),
    );
  }
}
