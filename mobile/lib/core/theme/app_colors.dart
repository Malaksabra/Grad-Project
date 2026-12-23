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

/// One soft color family per section of the child's page. The fill is the
/// circle, the ring its border and the ink the icon and the titles. All six
/// are as light as each other, so none pulls the child's eye more.
class SectionHue {
  const SectionHue({required this.fill, required this.ring, required this.ink});

  final Color fill;
  final Color ring;
  final Color ink;

  // Each color on its own too, for const widgets.
  static const Color communicationFill = Color(0xFFDCEEFB);
  static const Color communicationRing = Color(0xFF9FCDEF);
  static const Color communicationInk = Color(0xFF2167A1);
  static const Color dailyRoutineFill = Color(0xFFFFF1C2);
  static const Color dailyRoutineRing = Color(0xFFF2CF6B);
  static const Color dailyRoutineInk = Color(0xFF7A5100);
  static const Color selfRelianceFill = Color(0xFFDDF3E6);
  static const Color selfRelianceRing = Color(0xFF98D4AF);
  static const Color selfRelianceInk = Color(0xFF2C7A4B);
  static const Color storiesFill = Color(0xFFFFE4D3);
  static const Color storiesRing = Color(0xFFF4B58F);
  static const Color storiesInk = Color(0xFF9A4A18);
  static const Color signsFill = Color(0xFFFDE2EA);
  static const Color signsRing = Color(0xFFEFA9BE);
  static const Color signsInk = Color(0xFFA33A5B);
  static const Color gamesFill = Color(0xFFEAE4FA);
  static const Color gamesRing = Color(0xFFBFB0EC);
  static const Color gamesInk = Color(0xFF5B48A8);

  static const SectionHue communication = SectionHue(
    fill: communicationFill,
    ring: communicationRing,
    ink: communicationInk,
  );
  static const SectionHue dailyRoutine = SectionHue(
    fill: dailyRoutineFill,
    ring: dailyRoutineRing,
    ink: dailyRoutineInk,
  );
  static const SectionHue selfReliance = SectionHue(
    fill: selfRelianceFill,
    ring: selfRelianceRing,
    ink: selfRelianceInk,
  );
  static const SectionHue stories = SectionHue(
    fill: storiesFill,
    ring: storiesRing,
    ink: storiesInk,
  );
  static const SectionHue signs = SectionHue(
    fill: signsFill,
    ring: signsRing,
    ink: signsInk,
  );
  static const SectionHue games = SectionHue(
    fill: gamesFill,
    ring: gamesRing,
    ink: gamesInk,
  );
}
