import 'package:flutter/material.dart';

import '../games_colors.dart';
import 'games_image.dart';

/// One piece of the picture. It draws the part of the whole picture that
/// belongs to ([row], [column]).
class PuzzlePieceView extends StatelessWidget {
  const PuzzlePieceView({
    super.key,
    required this.image,
    required this.row,
    required this.column,
    required this.rows,
    required this.columns,
    required this.isSelected,
    required this.onTap,
  });

  final String image;
  final int row;
  final int column;
  final int rows;
  final int columns;
  final bool isSelected;
  final VoidCallback onTap;

  // The border has the same width when chosen, so the picture does not move.
  static const double _border = 4;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? GamesColors.text : GamesColors.edge,
            width: _border,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: LayoutBuilder(
            builder: (context, box) {
              final width = box.maxWidth;
              final height = box.maxHeight;
              // The whole picture is drawn at the size of all the pieces
              // together, then moved so this piece's part shows.
              return OverflowBox(
                alignment: Alignment.topLeft,
                minWidth: width * columns,
                maxWidth: width * columns,
                minHeight: height * rows,
                maxHeight: height * rows,
                child: Transform.translate(
                  offset: Offset(-column * width, -row * height),
                  child: SizedBox(
                    width: width * columns,
                    height: height * rows,
                    child: GamesImage(image),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
