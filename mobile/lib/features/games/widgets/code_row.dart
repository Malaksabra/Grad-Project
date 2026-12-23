import 'dart:math';

import 'package:flutter/material.dart';

import '../games_colors.dart';
import '../games_styles.dart';
import '../games_texts.dart';
import '../logic/color_code_game.dart';

/// One row of colors with its number, and a hint under each color once the
/// row was checked.
class CodeRow extends StatelessWidget {
  const CodeRow({
    super.key,
    required this.number,
    required this.dot,
    required this.colors,
    required this.length,
    this.hints,
    this.isCurrent = false,
    this.onRemove,
  });

  static const double gap = 8;

  final int number;
  final double dot;
  final List<int> colors;
  final int length;
  final List<Hint>? hints;
  final bool isCurrent;
  final ValueChanged<int>? onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: isCurrent
          ? BoxDecoration(
              color: GamesColors.background,
              borderRadius: BorderRadius.circular(999),
            )
          : null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 32,
            child: Text(
              '$number',
              textAlign: TextAlign.center,
              style: GamesStyles.display(
                size: 15,
                color: isCurrent ? GamesColors.text : GamesColors.inkSoft,
              ),
            ),
          ),
          for (var place = 0; place < length; place++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: gap / 2),
              child: CodeDot(
                key: isCurrent ? ValueKey('slot_$place') : null,
                size: dot,
                color: place < colors.length ? colors[place] : null,
                hint: hints?[place],
                isCurrent: isCurrent,
                onTap: onRemove != null && place < colors.length
                    ? () => onRemove!(place)
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}

/// A place of a row: empty, or filled with a color, with a small hint badge.
class CodeDot extends StatelessWidget {
  const CodeDot({
    super.key,
    required this.size,
    this.color,
    this.hint,
    this.isCurrent = false,
    this.onTap,
  });

  final double size;
  final int? color;
  final Hint? hint;
  final bool isCurrent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final filled = color;
    final badge = hint;
    return GestureDetector(
      onTap: onTap,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled == null
                    ? Colors.white
                    : GamesColors.codeColors[filled],
                border: Border.all(
                  color: isCurrent ? GamesColors.edge : GamesColors.line,
                  width: 2,
                ),
              ),
            ),
            if (badge != null)
              PositionedDirectional(
                end: -size * 0.12,
                bottom: -size * 0.12,
                child: HintBadge(hint: badge, size: size * 0.5),
              ),
          ],
        ),
      ),
    );
  }
}

class HintBadge extends StatelessWidget {
  const HintBadge({super.key, required this.hint, required this.size});

  final Hint hint;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (icon, color, label) = switch (hint) {
      Hint.right => (
        Icons.check_rounded,
        GamesColors.correct,
        GamesTexts.hintRight,
      ),
      Hint.elsewhere => (
        Icons.sync_alt_rounded,
        GamesColors.hintElsewhere,
        GamesTexts.hintElsewhere,
      ),
      Hint.missing => (
        Icons.close_rounded,
        GamesColors.inkSoft,
        GamesTexts.hintMissing,
      ),
    };
    return Semantics(
      label: label,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Icon(icon, size: size * 0.7, color: Colors.white),
      ),
    );
  }
}

/// What the three hints mean, so the child and the parent can look back.
class CodeLegend extends StatelessWidget {
  const CodeLegend({super.key, this.only});

  /// The one hint to look at now: the others fade. Null shows them all.
  final Hint? only;

  @override
  Widget build(BuildContext context) {
    final style = GamesStyles.body(size: 13.6, color: GamesColors.inkSoft);
    Widget item(Hint hint, String text) => Opacity(
      opacity: only == null || only == hint ? 1 : 0.25,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          HintBadge(hint: hint, size: 22),
          const SizedBox(width: 4),
          Text(text, style: style),
        ],
      ),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 4,
      children: [
        item(Hint.right, GamesTexts.hintRight),
        item(Hint.elsewhere, GamesTexts.hintElsewhere),
        item(Hint.missing, GamesTexts.hintMissing),
      ],
    );
  }
}

/// The colors the child can choose from.
class CodePalette extends StatelessWidget {
  const CodePalette({super.key, required this.colorCount, required this.onTap});

  final int colorCount;
  final ValueChanged<int> onTap;

  static const double _gap = 8;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        // All the colors fit on one line.
        final size = min(
          48.0,
          (box.maxWidth - _gap * (colorCount - 1)) / colorCount,
        );
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var color = 0; color < colorCount; color++) ...[
              if (color > 0) const SizedBox(width: _gap),
              Semantics(
                button: true,
                label: GamesTexts.colorNames[color],
                excludeSemantics: true,
                child: GestureDetector(
                  key: ValueKey('color_$color'),
                  onTap: () => onTap(color),
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: GamesColors.codeColors[color],
                      border: Border.all(color: GamesColors.edge, width: 3),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
