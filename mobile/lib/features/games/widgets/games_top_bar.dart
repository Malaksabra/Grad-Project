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
    this.onHelp,
  });

  final String title;
  final VoidCallback onBack;

  /// Opens "how do we play?". No button if null.
  final VoidCallback? onHelp;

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
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GamesStyles.display(size: 22),
            ),
          ),
          if (onHelp != null) ...[
            const SizedBox(width: 12),
            Semantics(
              button: true,
              label: GamesTexts.practiceHelp,
              excludeSemantics: true,
              child: GestureDetector(
                key: const ValueKey('practice_help'),
                onTap: onHelp,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: _buttonSize,
                  height: _buttonSize,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.question_mark_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
