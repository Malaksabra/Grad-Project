import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

import '../Home/home_style.dart';
import 'logic/monthly_report.dart';
import 'models/home_questionnaire.dart';
import 'models/session_evaluation.dart';

/// Colors and sizes of the follow-up feature. The card colors follow the
/// Home section cards, so the new card looks like the others.
class FollowUpStyle {
  const FollowUpStyle._();

  static const HomeSectionColors card = HomeSectionColors(
    background: AppColors.primarySoft,
    accent: AppColors.primary,
    title: AppColors.primaryDark,
  );

  static const Color sheetBackground = Colors.white;
  static const Color mutedText = AppColors.mutedText;
  static const Color divider = AppColors.line;

  static const double radius = 24;
  static const double padding = 16;
  static const double spacing = 12;

  // Parent screens: at least 48 × 48 (requirement 18.2).
  static const double minButtonHeight = 52;

  // Every rating has an icon as well as a color (requirement 18.3).
  static IconData ratingIcon(SkillRating rating) => switch (rating) {
    SkillRating.improved => Icons.trending_up_rounded,
    SkillRating.same => Icons.trending_flat_rounded,
    SkillRating.needsMoreWork => Icons.flag_outlined,
  };

  static Color ratingColor(SkillRating rating) => switch (rating) {
    SkillRating.improved => AppColors.success,
    SkillRating.same => AppColors.mutedText,
    SkillRating.needsMoreWork => AppColors.alert,
  };

  // The same icons and colors as the specialist's ratings.
  static IconData changeIcon(HomeChange change) => switch (change) {
    HomeChange.better => ratingIcon(SkillRating.improved),
    HomeChange.same => ratingIcon(SkillRating.same),
    HomeChange.worse => Icons.trending_down_rounded,
  };

  static Color changeColor(HomeChange change) => switch (change) {
    HomeChange.better => ratingColor(SkillRating.improved),
    HomeChange.same => ratingColor(SkillRating.same),
    HomeChange.worse => ratingColor(SkillRating.needsMoreWork),
  };

  static const Color star = AppColors.reward;

  static IconData trendIcon(SectionTrend trend) => switch (trend) {
    SectionTrend.improved => Icons.trending_up_rounded,
    SectionTrend.same => Icons.trending_flat_rounded,
    SectionTrend.declined => Icons.trending_down_rounded,
    SectionTrend.noComparison => Icons.remove_rounded,
  };

  static Color trendColor(SectionTrend trend) => switch (trend) {
    SectionTrend.improved => AppColors.success,
    SectionTrend.same => AppColors.mutedText,
    SectionTrend.declined => AppColors.alert,
    SectionTrend.noComparison => AppColors.mutedText,
  };
}
