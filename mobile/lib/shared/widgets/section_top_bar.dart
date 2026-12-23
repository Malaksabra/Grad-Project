import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';

/// Top bar for section pages: back-to-home button.
class SectionTopBar extends StatelessWidget {
  const SectionTopBar({super.key, required this.onBack, this.title});

  final VoidCallback onBack;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          // First child = right side in RTL.
          SizedBox(
            width: 48,
            height: 48,
            child: IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.line),
              ),
              // Flips by itself, so "back" points to the right in Arabic.
              icon: const Icon(
                Icons.arrow_back,
                size: 24,
                color: AppColors.text,
              ),
              onPressed: onBack,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: AppFonts.display,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Same bar, but usable as Scaffold(appBar: ...) so the page body stays untouched.
/// The text size is capped here so the fixed-height bar never overflows.
class SectionAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SectionAppBar({super.key, required this.onBack, this.title});

  final VoidCallback onBack;
  final String? title;

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Material(
        color: AppColors.background,
        child: SafeArea(
          bottom: false,
          child: SectionTopBar(onBack: onBack, title: title),
        ),
      ),
    );
  }
}
