import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// The bar that gets shorter while the time runs out.
class TimeBar extends StatelessWidget {
  const TimeBar({super.key, required this.value});

  /// From 1.0 (full time) to 0.0 (time is up).
  final double value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 10,
      decoration: BoxDecoration(
        color: AppColors.track,
        borderRadius: BorderRadius.circular(99),
      ),
      alignment: AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: value.clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
      ),
    );
  }
}
