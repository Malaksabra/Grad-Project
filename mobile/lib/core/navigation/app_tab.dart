import 'package:flutter/material.dart';

import '../theme/section_colors.dart';

const String _imagesFolder = 'assets/images/navigation';

/// The main sections of the app, in tab bar order.
/// The first tab appears on the right because the app is right-to-left.
enum AppTab {
  home(
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
    label: '\u0627\u0644\u0631\u0626\u064A\u0633\u064A\u0629',
    imagePath: '$_imagesFolder/home.png',
    palette: SectionColors.home,
  ),
  communication(
    icon: Icons.chat_bubble_outline_rounded,
    selectedIcon: Icons.chat_bubble_rounded,
    label: '\u0627\u0644\u062A\u0648\u0627\u0635\u0644',
    imagePath: '$_imagesFolder/communication.png',
    palette: SectionColors.communication,
  ),
  routines(
    icon: Icons.schedule_rounded,
    selectedIcon: Icons.watch_later_rounded,
    label: 'الروتين',
    imagePath: '$_imagesFolder/routines.png',
    palette: SectionColors.routines,
  ),
  socialSituations(
    icon: Icons.people_outline_rounded,
    selectedIcon: Icons.people_rounded,
    label: 'المواقف',
    imagePath: '$_imagesFolder/social_situations.png',
    palette: SectionColors.socialSituations,
  ),
  play(
    icon: Icons.sports_esports_outlined,
    selectedIcon: Icons.sports_esports_rounded,
    label: '\u0627\u0644\u0644\u0639\u0628',
    imagePath: '$_imagesFolder/play.png',
    palette: SectionColors.play,
  );

  const AppTab({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.imagePath,
    required this.palette,
  });

  final IconData icon;

  /// The filled form, for the open tab.
  final IconData selectedIcon;
  final String label;
  final String imagePath;
  final SectionPalette palette;
}
