import 'package:flutter/material.dart';

import '../communication_colors.dart';
import '../communication_texts.dart';
import 'teddy_guide.dart';

/// The teddy breathes slowly and the child breathes with it: it grows while
/// breathing in and shrinks while breathing out.
class BreathingTeddy extends StatefulWidget {
  const BreathingTeddy({super.key});

  /// One breath in, or one breath out.
  static const Duration halfBreath = Duration(seconds: 4);

  @override
  State<BreathingTeddy> createState() => _BreathingTeddyState();
}

class _BreathingTeddyState extends State<BreathingTeddy>
    with SingleTickerProviderStateMixin {
  static const double _size = 160;
  static const double _smallScale = 0.75;
  static const double _gap = 12;

  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: BreathingTeddy.halfBreath,
    // With "remove animations" on, the teddy stays still but the words must
    // keep their slow pace.
    animationBehavior: AnimationBehavior.preserve,
  )..repeat(reverse: true);

  late final Animation<double> _scale = Tween<double>(
    begin: _smallScale,
    end: 1,
  ).animate(CurvedAnimation(parent: _breath, curve: Curves.easeInOut));

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCalm = MediaQuery.disableAnimationsOf(context);
    const teddy = SizedBox.square(dimension: _size, child: TeddyFace());

    return Column(
      children: [
        if (isCalm) teddy else ScaleTransition(scale: _scale, child: teddy),
        const SizedBox(height: _gap),
        AnimatedBuilder(
          animation: _breath,
          builder: (context, _) => Text(
            _breath.status == AnimationStatus.reverse
                ? CommunicationTexts.breatheOut
                : CommunicationTexts.breatheIn,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: CommunicationColors.text),
          ),
        ),
      ],
    );
  }
}
