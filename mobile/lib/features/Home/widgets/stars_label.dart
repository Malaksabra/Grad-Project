import 'package:flutter/material.dart';

import '../../../core/stars/stars_manager.dart';
import '../../../core/theme/app_colors.dart';

/// How many stars the child has, on a small warm label.
class StarsLabel extends StatelessWidget {
  const StarsLabel({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: StarsManager.instance,
      builder: (context, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.rewardSoft,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.reward, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, size: 26, color: AppColors.reward),
            const SizedBox(width: 6),
            Text(
              '${StarsManager.instance.totalStars}',
              style: const TextStyle(
                fontSize: 20,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: AppColors.onReward,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
