import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Lays [itemCount] items in rows of [columns], and stretches the cells to
/// fill all the space it is given. A last row with fewer items is centered.
/// It never scrolls, so give it a space with a fixed height.
class FilledGrid extends StatelessWidget {
  const FilledGrid({
    super.key,
    required this.columns,
    required this.itemCount,
    required this.itemBuilder,
    this.gap = 10,
    this.maxCellRatio,
  });

  final int columns;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  /// The space between two neighbor items.
  final double gap;

  /// How tall a cell may get for its width. The rows then stay in the middle
  /// of the space. Leave empty to always fill the space.
  final double? maxCellRatio;

  @override
  Widget build(BuildContext context) {
    final rows = (itemCount / columns).ceil();
    final grid = Column(
      children: [
        for (var row = 0; row < rows; row++)
          Expanded(child: _buildRow(context, row)),
      ],
    );
    final ratio = maxCellRatio;
    if (ratio == null) return grid;
    return LayoutBuilder(
      builder: (context, box) => Center(
        child: SizedBox(
          height: math.min(
            box.maxHeight,
            box.maxWidth / columns * ratio * rows,
          ),
          child: grid,
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, int row) {
    final first = row * columns;
    final inRow = math.min(columns, itemCount - first);
    // Every cell has flex 2, so a short row can be centered with spacers
    // while its cells stay as wide as the cells of a full row.
    final spare = columns - inRow;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (spare > 0) Spacer(flex: spare),
        for (var i = 0; i < inRow; i++)
          Expanded(
            flex: 2,
            child: Padding(
              padding: EdgeInsets.all(gap / 2),
              child: itemBuilder(context, first + i),
            ),
          ),
        if (spare > 0) Spacer(flex: spare),
      ],
    );
  }
}
