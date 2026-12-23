import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// A large tappable card with an image and a title, used for one activity.
class ActivityCard extends StatelessWidget {
  const ActivityCard({
    super.key,
    required this.title,
    required this.icon,
    required this.backgroundColor,
    required this.edgeColor,
    required this.textColor,
    required this.onTap,
    this.panelColor = AppColors.primarySoft,
  });

  final String title;
  final Widget icon;
  final Color backgroundColor;
  final Color edgeColor;
  final Color textColor;
  final VoidCallback onTap;

  /// Behind the picture. White for a picture that has a white background.
  final Color panelColor;

  static const double _radius = 28;
  static const double _panelRadius = 20;
  static const double _edgeHeight = 5;
  static const double _padding = 10;
  static const double _titleFontSize = 18;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(_radius);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: borderRadius,
        border: Border.all(color: edgeColor, width: 1.5),
        // A shadow without blur gives the card its solid bottom edge.
        boxShadow: [
          BoxShadow(color: edgeColor, offset: const Offset(0, _edgeHeight)),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(_padding),
            child: Column(
              children: [
                // The picture takes all the room the title leaves.
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(_padding),
                    decoration: BoxDecoration(
                      color: panelColor,
                      borderRadius: BorderRadius.circular(_panelRadius),
                    ),
                    child: Center(child: icon),
                  ),
                ),
                const SizedBox(height: _padding),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: textColor,
                    fontSize: _titleFontSize,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
