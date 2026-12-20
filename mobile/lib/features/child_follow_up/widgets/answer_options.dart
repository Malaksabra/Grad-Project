import 'package:flutter/material.dart';

import '../../Home/home_style.dart';
import '../follow_up_style.dart';

/// One choice in [AnswerOptions].
class AnswerOption<T> {
  const AnswerOption(this.value, this.label, {this.icon, this.iconColor});

  final T value;
  final String label;
  final IconData? icon;
  final Color? iconColor;
}

/// Big buttons to choose one answer from, in rows of [perRow].
class AnswerOptions<T> extends StatelessWidget {
  const AnswerOptions({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.perRow = 2,
  });

  final List<AnswerOption<T>> options;
  final T? selected;
  final ValueChanged<T> onSelected;
  final int perRow;

  static const double _gap = 8;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - _gap * (perRow - 1)) / perRow;
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (final option in options)
              SizedBox(
                // Rounded down, so a full row always fits.
                width: width.floorToDouble(),
                child: _OptionButton(
                  label: option.label,
                  icon: option.icon,
                  iconColor: option.iconColor,
                  isSelected: option.value == selected,
                  onTap: () => onSelected(option.value),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData? icon;
  final Color? iconColor;
  final bool isSelected;
  final VoidCallback onTap;

  static const double _radius = 14;
  static const double _iconSize = 20;

  @override
  Widget build(BuildContext context) {
    const colors = FollowUpStyle.card;
    // The chosen answer has a check mark as well as a color, so it does not
    // depend on color alone.
    final icon = isSelected ? Icons.check_circle_rounded : this.icon;

    return Semantics(
      button: true,
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: isSelected ? colors.background : FollowUpStyle.sheetBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radius),
          side: BorderSide(
            color: isSelected ? colors.accent : FollowUpStyle.divider,
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: FollowUpStyle.minButtonHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      size: _iconSize,
                      color: isSelected ? colors.accent : iconColor,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontFamily: HomeStyle.bodyFont,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? colors.title
                            : HomeStyle.primaryText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
