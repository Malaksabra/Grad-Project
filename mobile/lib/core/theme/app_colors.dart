import 'package:flutter/material.dart';

/// The app's palette. Four colors make its identity: [primary], [secondary],
/// [primarySoft] and [background]. Every other color here is a darker or
/// lighter shade of them, or a neutral for text and lines. Every page takes
/// its colors from here, so the whole app changes from one place.
class AppColors {
  const AppColors._();

  // The four colors of the app.
  static const Color primary = Color(0xFF2F7A85);
  static const Color secondary = Color(0xFFE0A458);
  static const Color primarySoft = Color(0xFFE3F0F1);
  static const Color background = Color(0xFFF7F5F0);

  // Shades of the main color. The soft one only sits on white, never on the
  // page background, where it would disappear.
  static const Color primaryDark = Color(0xFF225A62);
  static const Color primaryRing = Color(0xFFA9CBD0);

  // Shades of the warm color: stars, rewards and reminders.
  static const Color reward = secondary;
  static const Color rewardSoft = Color(0xFFFBEFDC);
  static const Color rewardRing = Color(0xFFEFCF9F);
  static const Color onReward = Color(0xFF5C3B0E);

  // Cards and lines.
  static const Color card = Colors.white;
  static const Color line = Color(0xFFDDD9CE);
  static const Color track = Color(0xFFE6E4DC);

  /// The solid bottom edge under the children's cards.
  static const Color cardEdge = Color(0xFFBCD6D9);

  /// The soft shadow under every card.
  static const Color shadow = Color(0x1A225A62);

  // Text.
  static const Color text = Color(0xFF22323A);
  static const Color mutedText = Color(0xFF56646A);
  static const Color disabledText = Color(0xFF8A9498);

  // Meaning colors: right answers and warnings only.
  static const Color success = Color(0xFF3F7D56);
  static const Color successSoft = Color(0xFFE4F0E8);
  static const Color alert = Color(0xFFB5573F);
  static const Color alertSoft = Color(0xFFF6E4DE);

  /// Kept for the theme: the seed is the main color.
  static const Color seed = primary;
}
