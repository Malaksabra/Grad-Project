import 'package:flutter/material.dart';

import '../../child_profile/character/child_friend.dart';
import '../communication_colors.dart';
import '../communication_texts.dart';

/// The child's friend, a boy or a girl, breathes slowly and the child breathes
/// along: the picture grows while breathing in and shrinks while breathing out.
class BreathingFriend extends StatefulWidget {
  const BreathingFriend({super.key});

  /// One breath in, or one breath out.
  static const Duration halfBreath = Duration(seconds: 4);

  @override
  State<BreathingFriend> createState() => _BreathingFriendState();
}

class _BreathingFriendState extends State<BreathingFriend>
    with SingleTickerProviderStateMixin {
  static const double _size = 160;
  static const double _smallScale = 0.75;
  static const double _gap = 12;

  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: BreathingFriend.halfBreath,
    // With "remove animations" on, the friend stays still but the words must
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
    const friend = ChildFriendFace(size: _size);

    return Column(
      children: [
        if (isCalm) friend else ScaleTransition(scale: _scale, child: friend),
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
