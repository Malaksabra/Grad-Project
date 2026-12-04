import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../games_colors.dart';
import '../games_styles.dart';
import '../games_texts.dart';
import '../logic/color_code_game.dart';
import '../models/color_code_level.dart';
import '../widgets/end_panel.dart';
import '../widgets/game_button.dart';
import '../widgets/game_play_layout.dart';
import '../widgets/time_label.dart';

/// The "guess the color code" page. The rules live in [ColorCodeGame]. This
/// screen owns the real timer, picks the texts, and draws the rows.
class ColorCodeGameScreen extends StatefulWidget {
  const ColorCodeGameScreen({
    super.key,
    required this.levelIndex,
    this.random,
    this.onFinished,
    this.savedProgress,
    this.onProgress,
  });

  /// The level number: 0, 1 or 2.
  final int levelIndex;

  /// For tests only: makes the hidden code repeatable.
  final Random? random;

  /// Called once when a round ends: true if the child won, false if the
  /// guesses or the level time ran out.
  final ValueChanged<bool>? onFinished;

  /// A level left in the middle earlier today, to continue it. A snapshot
  /// that does not fit is ignored and a new round starts.
  final Map<String, Object?>? savedProgress;

  /// Called with a snapshot each time the round changes, or with null when
  /// there is nothing to continue (the round is over or not started).
  final ValueChanged<Map<String, Object?>?>? onProgress;

  @override
  State<ColorCodeGameScreen> createState() => _ColorCodeGameScreenState();
}

class _ColorCodeGameScreenState extends State<ColorCodeGameScreen> {
  late final ColorCodeLevel _level;
  late final ColorCodeGame _game;

  Timer? _clock;
  final ScrollController _rowsScroll = ScrollController();
  String _message = GamesTexts.codeMessageStart;
  bool _hasReportedEnd = false;

  @override
  void initState() {
    super.initState();
    _level = ColorCodeLevel.all[widget.levelIndex];
    _game = ColorCodeGame(
      codeLength: _level.codeLength,
      colorCount: _level.colors,
      allowRepeats: _level.allowRepeats,
      attempts: _level.attempts,
      seconds: _level.seconds,
      random: widget.random,
    );
    final saved = widget.savedProgress;
    if (saved != null && _game.restore(saved)) {
      _message = GamesTexts.messageResume;
    }
  }

  @override
  void dispose() {
    _clock?.cancel();
    _rowsScroll.dispose();
    super.dispose();
  }

  void _startClock() {
    _clock = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(_game.tick);
      _reportProgress();
      if (_game.status != ColorCodeStatus.playing) {
        timer.cancel();
        _reportEnd();
      }
    });
  }

  void _reportEnd() {
    if (_hasReportedEnd || _game.status == ColorCodeStatus.playing) return;
    _hasReportedEnd = true;
    widget.onFinished?.call(_game.status == ColorCodeStatus.won);
  }

  void _reportProgress() => widget.onProgress?.call(_game.snapshot());

  void _act(CodeAction Function() action, {String? changedMessage}) {
    final outcome = action();
    if (outcome == CodeAction.ignored) return;
    _reportProgress();

    // The clock starts with the first color of the round.
    if (_clock == null) _startClock();

    setState(() {
      _message = switch (outcome) {
        CodeAction.changed =>
          changedMessage ??
              (_game.isRowFull
                  ? GamesTexts.codeMessageRowFull
                  : GamesTexts.codeMessageKeepGoing),
        CodeAction.checked => GamesTexts.codeMessageChecked(
          _game.guesses.last.rightCount,
        ),
        _ => _message,
      };
    });

    if (_game.status != ColorCodeStatus.playing) {
      _clock?.cancel();
      _reportEnd();
    }
  }

  void _newRound() {
    _clock?.cancel();
    _clock = null;
    _hasReportedEnd = false;
    setState(() {
      _game.restart();
      _message = GamesTexts.codeMessageStart;
    });
    _reportProgress();
  }

  @override
  Widget build(BuildContext context) {
    final status = _game.status;
    final playing = status == ColorCodeStatus.playing;
    return GamePlayLayout(
      pageTitle: GamesTexts.levelTitle(widget.levelIndex),
      guide: GamesTexts.codeGuide,
      heading: GamesTexts.codeGameTitle,
      trailing: TimeLabel(
        seconds: _game.remainingSeconds,
        style: GamesStyles.display(size: 20, color: GamesColors.text),
        iconSize: 26,
      ),
      timeFraction: _game.remainingFraction,
      message: _message,
      board: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (status == ColorCodeStatus.outOfGuesses)
            _CodeReveal(code: _game.code)
          else
            const _Legend(),
          const SizedBox(height: 8),
          Expanded(child: _buildRows()),
          if (playing) ...[
            const SizedBox(height: 10),
            _Palette(
              colorCount: _game.colorCount,
              onTap: (color) => _act(() => _game.addColor(color)),
            ),
            const SizedBox(height: 10),
            Center(
              child: GameButton(
                GamesTexts.codeConfirm,
                primary: true,
                onTap: _game.isRowFull ? () => _act(_game.confirm) : null,
              ),
            ),
          ],
        ],
      ),
      // After a win or the last guess the rows stay visible, with the end
      // panel under them. When the time is up, the panel covers them.
      resultCoversBoard: status == ColorCodeStatus.timeUp,
      result: playing
          ? null
          : EndPanel(
              won: status == ColorCodeStatus.won,
              compact: status != ColorCodeStatus.timeUp,
              lostTitle: status == ColorCodeStatus.outOfGuesses
                  ? GamesTexts.codeOutOfGuesses
                  : null,
              onPlayAgain: _newRound,
              onExit: () => Navigator.of(context).maybePop(),
            ),
    );
  }

  // One row for every guess the child has: the ones made, the one being
  // filled, and the empty ones still to come. The places are always laid
  // from left to right.
  Widget _buildRows() {
    final current = _game.guesses.length;
    final playing = _game.status == ColorCodeStatus.playing;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: LayoutBuilder(
        builder: (context, box) {
          // On a short screen the rows keep a size a child can tap, and
          // scroll so the row being filled is always in view.
          final rowHeight = max(box.maxHeight / _game.attempts, 38.0);
          final scrolls = rowHeight * _game.attempts > box.maxHeight + 0.5;
          final byWidth = (box.maxWidth - 40) / _game.codeLength - _CodeRow.gap;
          final dot = min(min(rowHeight * 0.82, byWidth), 48.0);
          if (scrolls) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!_rowsScroll.hasClients) return;
              final shown = min(current + 1, _game.attempts);
              final target = max(0.0, shown * rowHeight - box.maxHeight);
              _rowsScroll.jumpTo(
                min(target, _rowsScroll.position.maxScrollExtent),
              );
            });
          }
          final rows = Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < _game.attempts; i++)
                SizedBox(
                  height: rowHeight,
                  child: i < current
                      ? _CodeRow(
                          number: i + 1,
                          dot: dot,
                          colors: _game.guesses[i].colors,
                          hints: _game.guesses[i].hints,
                          length: _game.codeLength,
                        )
                      : _CodeRow(
                          number: i + 1,
                          dot: dot,
                          colors: i == current ? _game.row : const [],
                          length: _game.codeLength,
                          isCurrent: i == current && playing,
                          onRemove: i == current && playing
                              ? (place) => _act(
                                  () => _game.removeAt(place),
                                  changedMessage: GamesTexts.codeMessageRemoved,
                                )
                              : null,
                        ),
                ),
            ],
          );
          return scrolls
              ? SingleChildScrollView(controller: _rowsScroll, child: rows)
              : rows;
        },
      ),
    );
  }
}

/// One row of colors with its number, and a hint under each color once the
/// row was checked.
class _CodeRow extends StatelessWidget {
  const _CodeRow({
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
              child: _Dot(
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
class _Dot extends StatelessWidget {
  const _Dot({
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
                child: _HintBadge(hint: badge, size: size * 0.5),
              ),
          ],
        ),
      ),
    );
  }
}

class _HintBadge extends StatelessWidget {
  const _HintBadge({required this.hint, required this.size});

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
class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final style = GamesStyles.body(size: 13.6, color: GamesColors.inkSoft);
    Widget item(Hint hint, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _HintBadge(hint: hint, size: 22),
        const SizedBox(width: 4),
        Text(text, style: style),
      ],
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

/// Shows the hidden colors when the guesses ran out.
class _CodeReveal extends StatelessWidget {
  const _CodeReveal({required this.code});

  final List<int> code;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          GamesTexts.codeWas,
          style: GamesStyles.body(
            size: 15,
            weight: FontWeight.w600,
            color: GamesColors.text,
          ),
        ),
        const SizedBox(width: 8),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final color in code)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: _Dot(size: 26, color: color),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The colors the child can choose from.
class _Palette extends StatelessWidget {
  const _Palette({required this.colorCount, required this.onTap});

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
