import 'package:flutter/material.dart';

import '../games_colors.dart';
import '../games_images.dart';
import '../games_styles.dart';
import '../games_texts.dart';
import 'game_button.dart';
import 'game_icon.dart';

/// What is shown when the round is over, in any game.
///
/// A null [onPlayAgain] hides the "play again" button.
/// The [compact] form is smaller, so it can sit under the board without
/// hiding it.
class EndPanel extends StatelessWidget {
  const EndPanel({
    super.key,
    required this.won,
    required this.onExit,
    this.onPlayAgain,
    this.compact = false,
    this.lostTitle,
  });

  final bool won;
  final VoidCallback onExit;
  final VoidCallback? onPlayAgain;
  final bool compact;

  /// The title when the child did not win. Defaults to "the time is up".
  final String? lostTitle;

  @override
  Widget build(BuildContext context) {
    return compact ? _buildCompact() : _buildFull();
  }

  String get _title => won ? GamesTexts.won : (lostTitle ?? GamesTexts.timeUp);

  // The line under the time-up title, only when the round can be replayed.
  String? get _subtitle =>
      onPlayAgain == null ? null : GamesTexts.tryAgainQuestion;

  Widget _buildButtons({required bool big}) {
    final playAgain = onPlayAgain;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: [
        if (playAgain != null)
          GameButton(
            won ? GamesTexts.playAgain : GamesTexts.tryAgain,
            primary: true,
            big: big,
            onTap: playAgain,
          ),
        GameButton(
          GamesTexts.exit,
          primary: playAgain == null,
          big: big,
          onTap: onExit,
        ),
      ],
    );
  }

  Widget _buildFull() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (won)
          const Icon(Icons.star_rounded, size: 78, color: GamesColors.star)
        else
          const GameIcon(GamesImages.alarm, size: 64),
        Text(
          _title,
          textAlign: TextAlign.center,
          style: GamesStyles.display(size: 24),
        ),
        if (!won && _subtitle != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              _subtitle!,
              style: GamesStyles.body(color: GamesColors.inkSoft),
            ),
          ),
        const SizedBox(height: 14),
        _buildButtons(big: true),
      ],
    );
  }

  Widget _buildCompact() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (won)
              const Icon(Icons.star_rounded, size: 38, color: GamesColors.star)
            else
              const GameIcon(GamesImages.alarm, size: 34),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                _title,
                textAlign: TextAlign.center,
                style: GamesStyles.display(size: 20),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildButtons(big: false),
      ],
    );
  }
}
