import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

import '../../core/theme/section_colors.dart';

// Colors of the games section.
// The main two colors come from SectionColors.play, so the tab bar and the
// games pages always match. To change them, change them there only.
// The other colors are used inside the games pages only.
class GamesColors {
  const GamesColors._();

  // Same as the games tab.
  static Color get background => SectionColors.play.background;
  static Color get text => SectionColors.play.text;

  // The solid edge under the cards and buttons.
  static const Color edge = AppColors.cardEdge;

  // The thin border around the white panels.
  static const Color panelBorder = AppColors.line;

  // Neutral colors, copied from the prototype.
  static const Color ink = AppColors.text;
  static const Color inkSoft = AppColors.mutedText;

  // Lines, and the background of the white panels.
  static const Color line = AppColors.line;
  static const Color surface = AppColors.card;

  // Covers the board when the round is over (white at 95%).
  static const Color overlay = Color(0xF2FFFFFF);

  // The border of the right answer.
  static const Color correct = AppColors.success;

  // The star shown when the child wins.
  static const Color star = AppColors.reward;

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
