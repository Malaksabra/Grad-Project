import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// The strong card at the top of a section: its drawing, its name, and how
/// much of it is done.
class SectionHero extends StatelessWidget {
  const SectionHero({
    super.key,
    required this.title,
    required this.subtitle,
    required this.art,
    this.progress,
  });

  final String title;
  final String subtitle;
  final Widget art;

  /// From 0 to 1. Leave empty for a section with nothing to count.
  final double? progress;

  static const double _radius = 28;
  static const double _artBox = 80;
  static const double _barHeight = 8;
  static const Color _softWhite = Color(0xE6FFFFFF);
  static const Color _barTrack = Color(0x40FFFFFF);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final share = progress;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(_radius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x332F7A85),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: _artBox,
            height: _artBox,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: art,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: textTheme.bodyMedium?.copyWith(color: _softWhite),
                ),
                if (share != null) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(_barHeight),
                    child: LinearProgressIndicator(
                      value: share,
                      minHeight: _barHeight,
                      backgroundColor: _barTrack,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
