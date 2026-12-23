import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../child_profile/child_profile_texts.dart';
import '../../child_profile/current_child.dart';
import '../home_style.dart';

/// The greeting at the top of the parents' home page.
class WelcomeCard extends StatelessWidget {
  const WelcomeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ValueListenableBuilder(
          valueListenable: CurrentChild.instance,
          builder: (context, child, _) => Text(
            ChildProfileTexts.greeting(child),
            style: textTheme.headlineSmall?.copyWith(
              fontFamily: HomeStyle.headingFont,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
        ),
        Text(
          'ده ملخّص يوم طفلك.',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.mutedText),
        ),
      ],
    );
  }
}
