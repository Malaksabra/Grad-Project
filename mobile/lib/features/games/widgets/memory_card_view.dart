import 'dart:math';

import 'package:flutter/material.dart';

import '../games_colors.dart';
import '../games_images.dart';
import '../logic/memory_game.dart';
import 'game_icon.dart';
import 'games_image.dart';
import 'thick_box.dart';

/// One card. It turns around its middle when it is opened or closed.
class MemoryCardView extends StatelessWidget {
  const MemoryCardView({super.key, required this.card, required this.onTap});

  final MemoryCard card;
  final VoidCallback onTap;

  static const Duration _flip = Duration(milliseconds: 320);

  @override
  Widget build(BuildContext context) {
    final shown = card.isFaceUp || card.isMatched;

    return GestureDetector(
      onTap: card.isMatched ? null : onTap,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: shown ? 1 : 0),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : _flip,
        builder: (context, turn, _) => Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(pi * (turn < 0.5 ? turn : 1 - turn)),
          child: _buildSide(isFront: turn >= 0.5),
        ),
      ),
    );
  }

  Widget _buildSide({required bool isFront}) {
    return ThickBox(
      fill: Colors.white,
      border: isFront ? GamesColors.text : GamesColors.edge,
      radius: BorderRadius.circular(24),
      padding: const EdgeInsets.all(6),
      child: isFront
          ? WholeGamesImage(card.image)
          : const Center(
              child: GameIcon(
                GamesImages.question,
                size: 40,
                key: ValueKey('card_back'),
              ),
            ),
    );
  }
}
