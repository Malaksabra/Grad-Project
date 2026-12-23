import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../games_styles.dart';
import '../games_texts.dart';

/// The top bar of the pages inside the games section: a back button and a
/// title.
class GamesTopBar extends StatelessWidget {
  const GamesTopBar({
    super.key,
    required this.title,
    required this.onBack,
    this.trailing,
  });

  final String title;
  final VoidCallback onBack;

  /// A button at the end of the bar. Nothing if null.
  final Widget? trailing;

  static const double _buttonSize = 48;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 62),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: GamesTexts.back,
            excludeSemantics: true,
            child: GestureDetector(
              onTap: onBack,
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: _buttonSize,
                height: _buttonSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.line),
                ),
                // The same round button as the other sections. The arrow
                // flips by itself, so "back" points to the right in Arabic.
                child: const Icon(
                  Icons.arrow_back,
                  color: AppColors.text,
                  size: 24,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: _buildTitle()),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
        ],
      ),
    );
  }

  Widget _buildTitle() {
    final text = Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: GamesStyles.display(size: 22),
    );
    if (trailing == null) return text;
    // Next to a button the title gets smaller on a small phone, so the
    // number of the level is never cut.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: text,
    );
  }
}
