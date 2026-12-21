import 'package:flutter/material.dart';

import '../Home/home_style.dart';

/// Colors and sizes of the parents' tour. It uses the parents' home colors,
/// so the tour already looks like the area it introduces.
class ParentsTourStyle {
  const ParentsTourStyle._();

  static const Color background = HomeStyle.screenBackground;
  static const Color title = HomeStyle.primaryText;
  static const Color body = HomeStyle.primaryText;
  static const Color accent = HomeStyle.welcomeAccent;
  static const Color iconCircle = HomeStyle.welcomeGradientStart;
  static const Color inactiveDot = HomeStyle.badgeBorder;

  static const double padding = 24;
  static const double spacing = 16;
  static const double pictureHeight = 140;
  static const double iconCircleSize = 140;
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
      color: Color(0xFF2E7D32),
      background: Color(0xFFC8E6C9),
      icon: Icons.wb_sunny_rounded,
    ),
    (
      color: Color(0xFF1565C0),
      background: Color(0xFFBBDEFB),
      icon: Icons.checkroom_rounded,
    ),
    (
      color: Color(0xFF7C3AED),
      background: Color(0xFFDDD6FE),
      icon: Icons.sports_esports_rounded,
    ),
    (
      color: Color(0xFFE65100),
      background: Color(0xFFFFCC80),
      icon: Icons.record_voice_over_rounded,
    ),
    (
      color: Color(0xFF6A1B9A),
      background: Color(0xFFE1BEE7),
      icon: Icons.waving_hand_rounded,
    ),
    (
      color: Color(0xFFC2185B),
      background: Color(0xFFF8BBD0),
      icon: Icons.menu_book_rounded,
    ),
  ];
}
