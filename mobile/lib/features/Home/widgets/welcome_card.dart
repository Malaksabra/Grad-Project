import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../child_profile/child_profile_texts.dart';
import '../../child_profile/current_child.dart';
import '../home_style.dart';

/// The greeting at the top of the parents' home page. It speaks to the
/// parents; the name is only the child's, so it goes with the child's day.
class WelcomeCard extends StatelessWidget {
  const WelcomeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ChildProfileTexts.parentsGreeting,
          style: textTheme.headlineSmall?.copyWith(
            fontFamily: HomeStyle.headingFont,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        ValueListenableBuilder(
          valueListenable: CurrentChild.instance,
          builder: (context, child, _) => Text(
            ChildProfileTexts.daySummary(child),
            style: textTheme.bodyMedium?.copyWith(color: AppColors.mutedText),
          ),
        ),
      ],
    );
  }
}
