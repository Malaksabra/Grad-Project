import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/parent_card.dart';
import '../../Home/home_style.dart';
import '../follow_up_style.dart';

/// A titled white panel of the follow-up pages.
class FollowUpPanel extends StatelessWidget {
  const FollowUpPanel({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(FollowUpStyle.padding),
      decoration: BoxDecoration(
        color: FollowUpStyle.sheetBackground,
        borderRadius: BorderRadius.circular(FollowUpStyle.radius),
        border: Border.all(color: AppColors.line),
        boxShadow: ParentCard.shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SoftIconBox(
                size: 44,
                child: Icon(icon, color: FollowUpStyle.card.accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontFamily: HomeStyle.headingFont,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: FollowUpStyle.spacing),
          child,
        ],
      ),
    );
  }
}

/// A quiet line of text in the follow-up pages.
class FollowUpMutedText extends StatelessWidget {
  const FollowUpMutedText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(color: FollowUpStyle.mutedText),
    );
  }
}
