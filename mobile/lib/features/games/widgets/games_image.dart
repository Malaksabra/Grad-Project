import 'package:flutter/material.dart';

import '../games_colors.dart';

/// The whole picture, never cut, as big as the space allows and with soft
/// corners.
class WholeGamesImage extends StatelessWidget {
  const WholeGamesImage(this.path, {super.key});

  final String path;

  // In the picture's own pixels; it shrinks together with the picture.
  static const double _corner = 36;
  static const double _fallbackSize = 200;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: FittedBox(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_corner),
          child: Image.asset(
            path,
            errorBuilder: (context, error, stackTrace) => const Icon(
              Icons.image_outlined,
              color: GamesColors.line,
              size: _fallbackSize,
            ),
          ),
        ),
      ),
    );
  }
}

/// A picture from the assets. If the file is missing it shows a plain
/// placeholder, so one missing picture never breaks the whole page.
class GamesImage extends StatelessWidget {
  const GamesImage(this.path, {super.key, this.fit = BoxFit.cover});

  final String path;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) {
        return const ColoredBox(
          color: GamesColors.surface,
          child: Center(
            child: Icon(
              Icons.image_outlined,
              color: GamesColors.line,
              size: 40,
            ),
          ),
        );
      },
    );
  }
}
