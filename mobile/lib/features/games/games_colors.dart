import 'package:flutter/material.dart';

import '../../core/theme/section_colors.dart';

// Colors of the games section.
// The main two colors come from SectionColors.play, so the tab bar and the
// games pages always match. To change them, change them there only.
// The other colors are used inside the games pages only.
class GamesColors {
  const GamesColors._();

  // Same as the games tab (purple).
  static Color get background => SectionColors.play.background;
  static Color get text => SectionColors.play.text;

  // The strong purple used for borders, the timer bar and the play icons.
  static const Color edge = Color(0xFF9B79E0);

  // The faint purple border around the white panels (the edge at 45% opacity).
  static const Color panelBorder = Color(0x739B79E0);

  // Neutral colors, copied from the prototype.
  static const Color ink = Color(0xFF22304A);
  static const Color inkSoft = Color(0xFF5A6A86);

  // Soft lavender for lines and panel backgrounds.
  static const Color line = Color(0xFFE6DEF5);
  static const Color surface = Color(0xFFF6F2FD);

  // Covers the board when the round is over (the surface color at 90%).
  static const Color overlay = Color(0xE6F6F2FD);

  // The border of the right answer.
  static const Color correct = Color(0xFF4CBB7F);

  // The star shown when the child wins.
  static const Color star = Color(0xFFF5C73B);

  // The "connect the circuit" game: dark calm tiles, grey pipes that glow
  // blue when the power reaches them, and a warm yellow lamp.
  static const Color circuitTile = Color(0xFF34405C);
  static const Color circuitEmpty = Color(0xFF465373);
  static const Color circuitTileEdge = Color(0xFF232B3F);
  static const Color circuitPipe = Color(0xFFB9C2D3);
  static const Color circuitPower = Color(0xFF4FD1FF);
  static const Color circuitLamp = Color(0xFFFFD54F);

  // The "guess the color code" game: six clear colors that are easy to tell
  // apart, in the order of GamesTexts.colorNames.
  static const List<Color> codeColors = [
    Color(0xFFE53935), // red
    Color(0xFFFDD835), // yellow
    Color(0xFF1E88E5), // blue
    Color(0xFF43A047), // green
    Color(0xFFFB8C00), // orange
    Color(0xFF8E24AA), // purple
  ];

  // The hint "this color is in another place".
  static const Color hintElsewhere = Color(0xFFF59E0B);
}
