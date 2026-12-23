import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class HomeSectionColors {
  const HomeSectionColors({
    required this.background,
    required this.accent,
    required this.title,
  });

  final Color background;
  final Color accent;
  final Color title;
}

class HomeStyle {
  const HomeStyle._();

  static const Color screenBackground = AppColors.background;
  static const Color appBarBackground = AppColors.background;
  static const Color primaryText = AppColors.text;
  static const Color badgeBorder = AppColors.line;
  static const Color progressTrack = AppColors.track;
  static const Color iconCircle = Colors.white;

  static const Color welcomeGradientStart = AppColors.rewardSoft;
  static const Color welcomeGradientEnd = AppColors.primarySoft;
  static const Color welcomeAccent = AppColors.primary;

  static const HomeSectionColors communication = HomeSectionColors(
    background: AppColors.primarySoft,
    accent: AppColors.primaryRing,
    title: AppColors.primaryDark,
  );
  static const HomeSectionColors dailyRoutine = HomeSectionColors(
    background: AppColors.primarySoft,
    accent: AppColors.primaryRing,
    title: AppColors.primaryDark,
  );
  static const HomeSectionColors socialSituations = HomeSectionColors(
    background: AppColors.primarySoft,
    accent: AppColors.primaryRing,
    title: AppColors.primaryDark,
  );

  // أسماء الخطوط زي ما هي متسجلة في pubspec.yaml
  static const String headingFont = 'BalooBhaijaan2';
  static const String bodyFont = 'ReadexPro';

  static const double screenPadding = 16;
  static const double cardSpacing = 16;
  static const double cardRadius = 28;
  static const double cardDepth = 6;
  static const double iconCircleSize = 76;
  static const double iconSize = 44;
  static const double progressHeight = 12;
}

class HomeAssets {
  const HomeAssets._();

  static const String communication =
      'assets/images/navigation/communication.png';
  static const String routines = 'assets/images/navigation/routines.png';
  static const String socialSituations =
      'assets/images/navigation/social_situations.png';
}
