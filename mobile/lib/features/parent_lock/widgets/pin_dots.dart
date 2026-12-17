import 'package:flutter/material.dart';

import '../parent_lock_style.dart';

/// One circle per PIN digit, filled for the digits typed so far.
class PinDots extends StatelessWidget {
  const PinDots({super.key, required this.filled, required this.total});

  final int filled;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: '$filled / $total',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        // Digits are typed from left to right, even in Arabic.
        textDirection: TextDirection.ltr,
        children: [
          for (var i = 0; i < total; i++)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ParentLockStyle.pinDotGap / 2,
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: ParentLockStyle.pinDotSize,
                height: ParentLockStyle.pinDotSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < filled ? colors.primary : Colors.transparent,
                  border: Border.all(color: colors.primary, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
