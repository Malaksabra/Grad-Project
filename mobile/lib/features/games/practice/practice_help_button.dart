import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../games_texts.dart';
import '../models/game_kind.dart';
import '../widgets/game_icon.dart';

/// Opens "how do we play?" from inside a game. It looks like a tiny video:
/// the picture of the game, the hand of the practice on it, and a play sign,
/// so it is understood without words. The hand taps twice when the game
/// opens, then stays still.
class PracticeHelpButton extends StatefulWidget {
  const PracticeHelpButton({
    super.key,
    required this.game,
    required this.onTap,
  });

  final GameKind game;
  final VoidCallback onTap;

  static const double height = 52;

  @override
  State<PracticeHelpButton> createState() => _PracticeHelpButtonState();
}

class _PracticeHelpButtonState extends State<PracticeHelpButton>
    with SingleTickerProviderStateMixin {
  static const double _handSize = 34;

  late final AnimationController _taps = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  // The first part is a wait, until the practice has shrunk into the button.
  late final Animation<double> _press = TweenSequence<double>([
    TweenSequenceItem(tween: ConstantTween(1), weight: 30),
    for (var i = 0; i < 2; i++) ...[
      TweenSequenceItem(tween: Tween(begin: 1, end: 0.72), weight: 12),
      TweenSequenceItem(tween: Tween(begin: 0.72, end: 1), weight: 12),
      TweenSequenceItem(tween: ConstantTween(1), weight: 11),
    ],
  ]).animate(_taps);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The hand stays still when the phone is set to reduce motion.
    if (MediaQuery.disableAnimationsOf(context)) {
      _taps.value = 1;
    } else if (_taps.isDismissed) {
      _taps.forward();
    }
  }

  @override
  void dispose() {
    _taps.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      side: BorderSide(color: AppColors.primary, width: 2),
    );
    return Semantics(
      button: true,
      label: GamesTexts.practiceHelp,
      excludeSemantics: true,
      onTap: widget.onTap,
      child: Material(
        key: const ValueKey('practice_help'),
        color: Colors.white,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          child: SizedBox(
            height: PracticeHelpButton.height,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildGame(),
                Container(
                  width: 34,
                  color: AppColors.primary,
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    size: 32,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGame() {
    return SizedBox(
      width: 58,
      child: Stack(
        children: [
          Positioned(
            left: 5,
            top: 4,
            child: GameIcon(widget.game.image, size: 40),
          ),
          Positioned(
            left: 23,
            top: 16,
            child: ScaleTransition(
              scale: _press,
              // The finger tip stays in its place while it taps.
              alignment: const Alignment(-0.16, -0.6),
              child: const Icon(
                Icons.touch_app_rounded,
                size: _handSize,
                color: AppColors.primaryDark,
                shadows: [
                  Shadow(color: Colors.white, offset: Offset(1.5, 0)),
                  Shadow(color: Colors.white, offset: Offset(-1.5, 0)),
                  Shadow(color: Colors.white, offset: Offset(0, 1.5)),
                  Shadow(color: Colors.white, offset: Offset(0, -1.5)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
