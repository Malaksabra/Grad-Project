import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/feedback/reaction_overlay.dart';
import '../games_colors.dart';
import '../games_styles.dart';
import '../games_texts.dart';
import '../logic/color_code_game.dart';
import '../models/color_code_level.dart';
import '../widgets/clock_pauses_in_background.dart';
import '../widgets/code_row.dart';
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

class _ColorCodeGameScreenState extends State<ColorCodeGameScreen>
    with ClockPausesInBackground<ColorCodeGameScreen> {
  late final ColorCodeLevel _level;
  late final ColorCodeGame _game;

  Timer? _clock;

  @override
  Timer? get clock => _clock;

  @override
  void startClock() => _startClock();

  final ScrollController _rowsScroll = ScrollController();
  final ReactionFeedback _feedback = ReactionFeedback();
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
    if (saved != null) _game.restore(saved);
  }

  @override
  void dispose() {
    _clock?.cancel();
    _feedback.dispose();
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

  void _act(CodeAction Function() action) {
    final outcome = action();
    if (outcome == CodeAction.ignored) return;
    _reportProgress();

    // The clock starts with the first color of the round.
    if (_clock == null) _startClock();

    setState(() {});
    // After "جرّب": balloons if a color is in its place, "try again" if none.
    if (outcome == CodeAction.solved) {
      _feedback.good();
    } else if (outcome == CodeAction.checked) {
      if (_game.guesses.last.rightCount > 0) {
        _feedback.good();
      } else {
        _feedback.tryAgain();
      }
    }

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
      _feedback.clear();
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
      feedback: _feedback,
      board: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (status == ColorCodeStatus.outOfGuesses)
            _CodeReveal(code: _game.code)
          else
            const CodeLegend(),
          const SizedBox(height: 8),
          Expanded(child: _buildRows()),
          if (playing) ...[
            const SizedBox(height: 10),
            CodePalette(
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
          final byWidth = (box.maxWidth - 40) / _game.codeLength - CodeRow.gap;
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
                      ? CodeRow(
                          number: i + 1,
                          dot: dot,
                          colors: _game.guesses[i].colors,
                          hints: _game.guesses[i].hints,
                          length: _game.codeLength,
                        )
                      : CodeRow(
                          number: i + 1,
                          dot: dot,
                          colors: i == current ? _game.row : const [],
                          length: _game.codeLength,
                          isCurrent: i == current && playing,
                          onRemove: i == current && playing
                              ? (place) => _act(() => _game.removeAt(place))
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
                  child: CodeDot(size: 26, color: color),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
