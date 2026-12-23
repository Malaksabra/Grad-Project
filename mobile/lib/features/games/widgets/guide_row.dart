import 'package:flutter/material.dart';

import '../../../shared/widgets/guide_bubble.dart';

/// The child's friend with a speech bubble that tells the player what to do.
class GuideRow extends StatelessWidget {
  const GuideRow({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GuideBubble(text: text),
    );
  }
}
