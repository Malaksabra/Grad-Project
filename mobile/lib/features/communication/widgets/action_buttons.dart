import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../communication_colors.dart';
import '../communication_texts.dart';

/// The big main button of a page, grayed out when it cannot be pressed.
class PrimaryActionButton extends StatelessWidget {
  const PrimaryActionButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  static const double _height = 56;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        disabledBackgroundColor: AppColors.track,
        disabledForegroundColor: AppColors.disabledText,
        minimumSize: const Size(0, _height),
      ),
      child: Text(label),
    );
  }
}

/// The "sound" button that reads the sentence out loud.
class SoundButton extends StatelessWidget {
  const SoundButton({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  static const double _height = 56;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.volume_up_rounded),
      label: const Text(CommunicationTexts.sound),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, _height),
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
    );
  }
}

/// A pill button that selects a category; the selected one is filled.
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.title,
    required this.emoji,
    this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String emoji;

  /// Shown instead of the emoji, when given.
  final IconData? icon;
  final bool isSelected;
  final VoidCallback onTap;

  static const double _borderWidth = 1.5;
  static const double _minHeight = 48;
  static const double _horizontalPadding = 14;
  static const double _spacing = 6;
  static const double _iconSize = 20;

  @override
  Widget build(BuildContext context) {
    const shape = StadiumBorder();
    final textColor = isSelected ? Colors.white : CommunicationColors.text;

    return Material(
      color: isSelected ? AppColors.primary : Colors.white,
      shape: shape.copyWith(
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.primaryRing,
          width: _borderWidth,
        ),
      ),
      child: InkWell(
        customBorder: shape,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _minHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null)
                  Icon(
                    icon,
                    size: _iconSize,
                    color: isSelected ? Colors.white : AppColors.primary,
                  )
                else
                  Text(emoji),
                const SizedBox(width: _spacing),
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(color: textColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
