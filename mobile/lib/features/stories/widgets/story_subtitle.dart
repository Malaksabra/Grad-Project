import 'package:flutter/material.dart';

import '../stories_colors.dart';

/// A told sentence shown like a film subtitle: a light strip, in the
/// stories' colors, that sits on, or under, the story picture. It marks the
/// sentence as part of the story, so it does not look like one more answer.
class StorySubtitle extends StatelessWidget {
  const StorySubtitle({super.key, required this.text, this.trailing});

  final String text;

  /// A button next to the words, like the read-aloud button.
  final Widget? trailing;

  static const Color background = Color(0xF2FFFFFF);
  static const Color textColor = StoriesColors.text;
  static const double _fontSize = 22;
  static const double _padding = 14;

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    return ColoredBox(
      color: background,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: _padding,
          vertical: _padding / 2,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: textColor,
                  fontSize: _fontSize,
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                ),
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }
}
