import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// A family of three colors. Every card of the communication section picks
/// one; blue is the default. Both are white cards on the warm background, so
/// the whole app looks like one. A new family is one new line here.
enum CommunicationHue {
  blue(
    background: Colors.white,
    edge: AppColors.cardEdge,
    text: AppColors.primaryDark,
  ),
  green(
    background: Colors.white,
    edge: AppColors.cardEdge,
    text: AppColors.primaryDark,
  );

  const CommunicationHue({
    required this.background,
    required this.edge,
    required this.text,
  });

  final Color background;
  final Color edge;
  final Color text;
}

/// Colors of the communication section. They are `const`, so they can be
/// used inside const widgets. Background, edge and text are the blue family.
class CommunicationColors {
  const CommunicationColors._();

  static const Color background = AppColors.primarySoft;
  static const Color edge = AppColors.cardEdge;
  static const Color text = AppColors.primaryDark;

  // The teddy.
  static const Color teddyFace = Color(0xFFE8B98A);
  static const Color teddyEar = Color(0xFFC98E5B);
  static const Color teddyCheek = Color(0xFFF2A0A0);
  static const Color teddyEye = Color(0xFF3B2A20);
  static const Color teddyNose = Color(0xFF5A3A28);
}
