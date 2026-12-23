import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'app_tab.dart';

/// The bottom bar of the parents' area: a line icon per section; the selected
/// one is filled, on a solid pill.
class AppTabBar extends StatelessWidget {
  const AppTabBar({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  final AppTab selectedTab;
  final ValueChanged<AppTab> onTabSelected;

  static const double _barPadding = 6;
  static const double _baseTabHeight = 72;

  @override
  Widget build(BuildContext context) {
    // Tabs grow with the user's text size, so labels are never cut off.
    final tabHeight = MediaQuery.textScalerOf(context).scale(_baseTabHeight);

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(_barPadding),
          child: Row(
            children: [
              for (final tab in AppTab.values)
                Expanded(
                  child: _TabItem(
                    tab: tab,
                    height: tabHeight,
                    isSelected: tab == selectedTab,
                    onTap: () => onTabSelected(tab),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.tab,
    required this.height,
    required this.isSelected,
    required this.onTap,
  });

  final AppTab tab;
  final double height;
  final bool isSelected;
  final VoidCallback onTap;

  static const double _radius = 16;
  static const double _pillWidth = 56;
  static const double _pillHeight = 32;
  static const double _iconSize = 24;
  static const double _spacing = 4;
  static const double _labelFontSize = 12;
  static const Duration _animationDuration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.primaryDark : AppColors.mutedText;

    return InkWell(
      borderRadius: BorderRadius.circular(_radius),
      onTap: onTap,
      child: SizedBox(
        height: height,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: _animationDuration,
              width: _pillWidth,
              height: _pillHeight,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(_pillHeight),
              ),
              child: Icon(
                isSelected ? tab.selectedIcon : tab.icon,
                color: isSelected ? Colors.white : color,
                size: _iconSize,
              ),
            ),
            const SizedBox(height: _spacing),
            Text(
              tab.label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: color,
                fontSize: _labelFontSize,
                height: 1.2,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
