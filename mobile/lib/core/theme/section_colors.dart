import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The two colors of a section: a soft background and a darker text color.
class SectionPalette {
  const SectionPalette({required this.background, required this.text});

  final Color background;
  final Color text;
}

/// One palette per section. Each section owner changes their own palette here.
/// Inside the app every section uses the same main color, so the whole app
/// looks like one.
class SectionColors {
  const SectionColors._();

  static const SectionPalette home = SectionPalette(
    background: AppColors.primarySoft,
    text: AppColors.primaryDark,
  );
  static const SectionPalette communication = SectionPalette(
    background: AppColors.primarySoft,
    text: AppColors.primaryDark,
  );
  static const SectionPalette routines = SectionPalette(
    background: AppColors.primarySoft,
    text: AppColors.primaryDark,
  );
  static const SectionPalette socialSituations = SectionPalette(
    background: AppColors.primarySoft,
    text: AppColors.primaryDark,
  );
  static const SectionPalette play = SectionPalette(
    background: AppColors.primarySoft,
    text: AppColors.primaryDark,
  );
}
