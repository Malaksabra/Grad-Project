import 'package:flutter/material.dart';

import '../games_colors.dart';
import '../logic/odd_one_out_game.dart';
import 'games_image.dart';
import 'thick_box.dart';

class OddItemView extends StatelessWidget {
  const OddItemView({super.key, required this.item, required this.onTap});

  final OddItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        // A wrong picture fades, so the child sees it was already tried.
        opacity: item.isWrongPick ? 0.35 : 1,
        child: ThickBox(
          fill: Colors.white,
          border: item.isCorrectPick ? GamesColors.correct : GamesColors.edge,
          radius: BorderRadius.circular(24),
          padding: const EdgeInsets.all(6),
          child: WholeGamesImage(item.image),
        ),
      ),
    );
  }
}
