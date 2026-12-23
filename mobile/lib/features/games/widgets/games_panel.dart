import 'package:flutter/material.dart';

import '../../../shared/widgets/parent_card.dart';
import '../games_colors.dart';

/// The white panel with a thin border that holds the content of a
/// games page.
class GamesPanel extends StatelessWidget {
  const GamesPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GamesColors.surface,
        borderRadius: BorderRadius.circular(ParentCard.radius),
        border: Border.all(color: GamesColors.panelBorder),
        boxShadow: ParentCard.shadow,
      ),
      child: child,
    );
  }
}
