import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// The colors of the boy and the girl. The clothes use the app's palette;
/// only the hair and the skin have natural colors.
class CharacterColors {
  const CharacterColors._();

  static const Color hairDark = Color(0xFF4A2D1A);
  static const Color hair = Color(0xFF6B4326);
  static const Color hairLight = Color(0xFF8A5A35);
  static const Color pupil = Color(0xFF24150C);

  static const Color skin = Color(0xFFFBE0C3);
  static const Color skinShade = Color(0xFFEFC29B);
  static const Color skinLine = Color(0xFFE3A97F);
  static const Color blush = Color(0x80EE9F86);
  static const Color lips = Color(0xFF8C4A3A);
  static const Color mouth = Color(0xFF7A2F2A);
  static const Color tongue = Color(0xFFE8857A);

  static const Color teal = AppColors.primary;
  static const Color tealShade = Color(0xFF286B75);
  static const Color tealDark = AppColors.primaryDark;
  static const Color tealDarkest = Color(0xFF1B484F);
  static const Color tealLight = Color(0xFF3B8B97);
  static const Color tealSoft = Color(0xFF5C9BA4);

  static const Color gold = AppColors.secondary;
  static const Color goldDark = Color(0xFFC98B3D);
  static const Color goldDarkest = Color(0xFFA8752F);
  static const Color sand = AppColors.rewardRing;
  static const Color sandShade = Color(0xFFDDB67A);
  static const Color cream = AppColors.rewardSoft;

  static const Color white = Colors.white;
  static const Color whiteFar = Color(0xFFE9E2D3);
  static const Color shoeSole = Color(0xFFE4DCCB);
  static const Color shoeSoleFar = Color(0xFFC9BFA9);
}
