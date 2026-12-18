import 'package:flutter/material.dart';

/// A large button in the same style as the activity cards.
/// It looks faded and does nothing when [onPressed] is null.
class StoryNavigationButton extends StatelessWidget {
  const StoryNavigationButton({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.edgeColor,
    required this.textColor,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final Color backgroundColor;
  final Color edgeColor;
  final Color textColor;
  final VoidCallback? onPressed;

  /// A picture before the label, like a phone turning sideways.
  final IconData? icon;

  static const double _radius = 28;
  static const double _edgeHeight = 6;
  static const double _height = 64;
  static const double _fontSize = 20;
  static const double _iconSize = 30;
  static const double _iconGap = 10;
  static const double _disabledOpacity = 0.5;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(_radius);

    return Opacity(
      opacity: onPressed == null ? _disabledOpacity : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: borderRadius,
          boxShadow: [
            BoxShadow(color: edgeColor, offset: const Offset(0, _edgeHeight)),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: borderRadius,
            onTap: onPressed,
            child: SizedBox(
              height: _height,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: textColor, size: _iconSize),
                      const SizedBox(width: _iconGap),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: textColor,
                          fontSize: _fontSize,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
