import 'package:flutter/material.dart';

import '../parents_tour_style.dart';
import '../parents_tour_texts.dart';

/// Small dots that show which page of the tour is open. Screen readers hear
/// "صفحة 2 من 5" instead of the dots.
class TourDots extends StatelessWidget {
  const TourDots({super.key, required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: ParentsTourTexts.pageLabel(number: current + 1, total: count),
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var index = 0; index < count; index++)
              _Dot(isActive: index == current),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: ParentsTourStyle.pageChange,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: isActive
          ? ParentsTourStyle.activeDotWidth
          : ParentsTourStyle.dotSize,
      height: ParentsTourStyle.dotSize,
      decoration: BoxDecoration(
        color: isActive
            ? ParentsTourStyle.accent
            : ParentsTourStyle.inactiveDot,
        borderRadius: BorderRadius.circular(ParentsTourStyle.dotSize),
      ),
    );
  }
}
