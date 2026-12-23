import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../Home/home_style.dart';

/// Colors and sizes of the parents' tour. It uses the parents' home colors,
/// so the tour already looks like the area it introduces.
class ParentsTourStyle {
  const ParentsTourStyle._();

  static const Color background = HomeStyle.screenBackground;
  static const Color title = HomeStyle.primaryText;
  static const Color body = HomeStyle.primaryText;
  static const Color accent = AppColors.primary;
  static const Color iconCircle = AppColors.card;
  static const Color inactiveDot = HomeStyle.badgeBorder;

  static const double padding = 24;
  static const double spacing = 16;
  static const double pictureHeight = 170;
  static const double iconCircleSize = 170;
  static const double iconSize = 72;
  static const double dotSize = 10;
  static const double activeDotWidth = 26;
  static const double minButtonHeight = 52;

  static const Duration pageChange = Duration(milliseconds: 300);

  // The phone handed to the child, on the last page.
  static const double handOverPhoneSize = 44;
  static const double handOverArrowSize = 26;
  static const double handOverChildSize = 56;

  // The small circles of the child's page drawing, with the same colors and
  // icons as the circles on the real page.
  static const double previewCircleSize = 30;
  static const double previewIconSize = 16;
  static const double previewGap = 6;
  static const List<({Color color, Color background, IconData icon})>
  childPageCircles = [
    (
      color: SectionHue.communicationInk,
      background: SectionHue.communicationFill,
      icon: Icons.chat_bubble_outline_rounded,
    ),
    (
      color: SectionHue.dailyRoutineInk,
      background: SectionHue.dailyRoutineFill,
      icon: Icons.schedule_rounded,
    ),
    (
      color: SectionHue.selfRelianceInk,
      background: SectionHue.selfRelianceFill,
      icon: Icons.checkroom_rounded,
    ),
    (
      color: SectionHue.storiesInk,
      background: SectionHue.storiesFill,
      icon: Icons.menu_book_rounded,
    ),
    (
      color: SectionHue.signsInk,
      background: SectionHue.signsFill,
      icon: Icons.sentiment_satisfied_alt_rounded,
    ),
    (
      color: SectionHue.gamesInk,
      background: SectionHue.gamesFill,
      icon: Icons.sports_esports_outlined,
    ),
  ];
}
