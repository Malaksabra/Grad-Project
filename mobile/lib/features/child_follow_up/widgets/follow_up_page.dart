import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../../../shared/widgets/section_art.dart';
import '../../../shared/widgets/section_hero.dart';
import '../../../shared/widgets/section_top_bar.dart';
import '../follow_up_style.dart';

/// The frame of a page about following the child: the back button, then the
/// strong card with the page's drawing, like the pages of the main sections.
class FollowUpPage extends StatelessWidget {
  const FollowUpPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.art,
    required this.children,
  });

  final String title;
  final String subtitle;
  final SectionArtKind art;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: SectionAppBar(onBack: () => Navigator.of(context).pop()),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          SectionHero(title: title, subtitle: subtitle, art: SectionArt(art)),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }
}

/// The main button of a follow-up page.
class FollowUpButton extends StatelessWidget {
  const FollowUpButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.secondary,
        foregroundColor: AppColors.text,
        minimumSize: const Size.fromHeight(FollowUpStyle.minButtonHeight),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}

/// The title over a list of older answers or evaluations.
class FollowUpHeading extends StatelessWidget {
  const FollowUpHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: AppFonts.display,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.text,
        ),
      ),
    );
  }
}
