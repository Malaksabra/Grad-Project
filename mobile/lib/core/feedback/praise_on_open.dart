import 'package:flutter/material.dart';

import 'reaction_overlay.dart';

/// Plays the shared balloons once over [child], as soon as it shows. Use it
/// around a completion message (4.4), for example inside `showDialog`.
class PraiseOnOpen extends StatefulWidget {
  const PraiseOnOpen({super.key, required this.child});

  final Widget child;

  @override
  State<PraiseOnOpen> createState() => _PraiseOnOpenState();
}

class _PraiseOnOpenState extends State<PraiseOnOpen> {
  final ReactionFeedback _reaction = ReactionFeedback();

  @override
  void initState() {
    super.initState();
    // The overlay listens only once it is on the screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reaction.good();
    });
  }

  @override
  void dispose() {
    _reaction.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        // A dialog has no Material around it, and texts need one.
        Material(
          type: MaterialType.transparency,
          child: ReactionOverlay(feedback: _reaction),
        ),
      ],
    );
  }
}
