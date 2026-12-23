import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../games_styles.dart';
import '../games_texts.dart';
import '../logic/color_code_game.dart';
import '../widgets/code_row.dart';
import '../widgets/game_button.dart';
import 'practice.dart';

/// Three hidden colors on top, and rows of guesses under them. After each
/// guess every color shows what its hint means by moving: a right color goes
/// straight up to its place, a color that belongs elsewhere goes to its other
/// place, and a color that is not hidden fades away.
class ColorCodePractice extends Practice {
  static const int _length = 3;
  static const int _colorCount = 4;

  /// Red, blue, green.
  static const List<int> _code = [0, 2, 3];

  /// Red is right, green belongs elsewhere, yellow is not hidden.
  static const List<int> _demoGuess = [0, 3, 1];

  static const Duration _beat = Duration(milliseconds: 700);
  static const int _beatsPerHint = 3;

  final List<Guess> _guesses = [];
  final List<int> _row = [];
  final Set<int> _revealed = {};
  bool _isTrying = false;
  bool _isDone = false;

  /// The beat of the explanation, or null when nothing is explained. Each
  /// hint takes [_beatsPerHint]: show it, move the color, uncover its place.
  int? _explainBeat;

  List<Guess> get guesses => List.unmodifiable(_guesses);

  /// The hidden places that were uncovered.
  Set<int> get revealed => Set.unmodifiable(_revealed);

  @override
  List<PracticeStep> get demo => const [
    PracticeStep('color_0'),
    PracticeStep('color_3'),
    PracticeStep('color_1'),
    PracticeStep('confirm', pause: Duration(milliseconds: 7200)),
  ];

  @override
  void startDemo() => _start(isTrying: false);

  // The child continues after the guess the hand made.
  @override
  void startTry() => _start(isTrying: true);

  void _start({required bool isTrying}) {
    cancelLater();
    _guesses.clear();
    _row.clear();
    _revealed.clear();
    _explainBeat = null;
    _isDone = false;
    _isTrying = isTrying;
    if (isTrying) {
      _guesses.add(
        Guess(_demoGuess, ColorCodeGame.hintsFor(_code, _demoGuess)),
      );
      _revealed.addAll([0, 2]);
    }
    notifyListeners();
  }

  @override
  bool get isDone => _isDone;

  bool get _isFull => _row.length == _length;
  bool get _canPlay => _explainBeat == null && !_isDone;

  @override
  String? get hint {
    if (!_canPlay) return null;
    return _isFull ? 'confirm' : 'color_${_code[_row.length]}';
  }

  @override
  void tap(String id) {
    if (!_canPlay) return;
    if (id == 'confirm') {
      if (!_isFull) return;
      _guesses.add(Guess(List.of(_row), ColorCodeGame.hintsFor(_code, _row)));
      _row.clear();
      _explainBeat = 0;
      later(_beat, _nextBeat);
    } else if (id.startsWith('slot_')) {
      final place = int.parse(id.substring('slot_'.length));
      if (place >= _row.length) return;
      _row.removeAt(place);
    } else {
      if (_isFull) return;
      _row.add(int.parse(id.substring('color_'.length)));
    }
    notifyListeners();
  }

  void _nextBeat() {
    final beat = _explainBeat! + 1;
    if (beat == _length * _beatsPerHint) {
      _explainBeat = null;
      _isDone = _isTrying;
    } else {
      _explainBeat = beat;
      if (beat % _beatsPerHint == _beatsPerHint - 1) {
        final home = _homeOf(beat ~/ _beatsPerHint);
        if (home != null) _revealed.add(home);
      }
      later(_beat, _nextBeat);
    }
    notifyListeners();
  }

  /// The hidden place the color at [place] of the last guess belongs to.
  int? _homeOf(int place) => switch (_guesses.last.hints[place]) {
    Hint.right => place,
    Hint.elsewhere => _code.indexOf(_guesses.last.colors[place]),
    Hint.missing => null,
  };

  // ---- Drawing ----

  static const double _dot = 50;
  static const double _pitch = 68;
  static const double _hiddenTop = 44;
  static const double _guessTop = 124;
  static const double _guessPitch = 66;
  static const double _paletteTop = 268;
  static const double _confirmTop = 336;

  @override
  Size get boardSize => const Size(320, 394);

  double _left(int place, [int count = _length]) =>
      (boardSize.width - _dot) / 2 + (place - (count - 1) / 2) * _pitch;

  Widget _at(double left, double top, Widget child) =>
      Positioned(left: left, top: top, child: child);

  @override
  Widget buildBoard(SpotBuilder spot, ValueChanged<String> onTap) {
    final beat = _explainBeat;
    final current = beat == null ? null : beat ~/ _beatsPerHint;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: CodeLegend(
                only: current == null ? null : _guesses.last.hints[current],
              ),
            ),
          ),
          for (var place = 0; place < _length; place++)
            _at(
              _left(place),
              _hiddenTop,
              _revealed.contains(place)
                  ? CodeDot(size: _dot, color: _code[place])
                  : const _HiddenDot(size: _dot),
            ),
          for (var i = 0; i < _guesses.length; i++) ..._buildGuess(i, current),
          if (_canPlay)
            for (var place = 0; place < _length; place++)
              _at(
                _left(place),
                _guessTop + _guesses.length * _guessPitch,
                CodeDot(
                  key: ValueKey('practice_slot_$place'),
                  size: _dot,
                  color: place < _row.length ? _row[place] : null,
                  isCurrent: true,
                  onTap: () => onTap('slot_$place'),
                ),
              ),
          if (beat != null) _buildMovingColor(beat),
          for (var color = 0; color < _colorCount; color++)
            _at(
              _left(color, _colorCount),
              _paletteTop,
              Semantics(
                button: true,
                label: GamesTexts.colorNames[color],
                child: spot(
                  'color_$color',
                  CodeDot(
                    key: ValueKey('practice_color_$color'),
                    size: _dot,
                    color: color,
                    isCurrent: true,
                    onTap: () => onTap('color_$color'),
                  ),
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            top: _confirmTop,
            child: Center(
              child: spot(
                'confirm',
                GameButton(
                  GamesTexts.codeConfirm,
                  primary: true,
                  onTap: _isFull && _canPlay ? () => onTap('confirm') : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // While a guess is explained, its hints appear one after the other.
  Iterable<Widget> _buildGuess(int index, int? current) sync* {
    final guess = _guesses[index];
    final isExplained = current != null && index == _guesses.length - 1;
    for (var place = 0; place < _length; place++) {
      final hint = isExplained && place > current ? null : guess.hints[place];
      yield _at(
        _left(place),
        _guessTop + index * _guessPitch,
        AnimatedOpacity(
          opacity: hint == Hint.missing ? 0.4 : 1,
          duration: _beat,
          child: CodeDot(size: _dot, color: guess.colors[place], hint: hint),
        ),
      );
    }
  }

  // The color being explained, on its way up to the place it belongs to.
  Widget _buildMovingColor(int beat) {
    final place = beat ~/ _beatsPerHint;
    final home = _homeOf(place);
    final hasMoved = beat % _beatsPerHint > 0;
    if (home == null) return const SizedBox.shrink();
    return AnimatedPositioned(
      key: ValueKey('practice_moving_${_guesses.length}_$place'),
      duration: _beat,
      curve: Curves.easeInOut,
      left: _left(hasMoved ? home : place),
      top: hasMoved
          ? _hiddenTop
          : _guessTop + (_guesses.length - 1) * _guessPitch,
      child: IgnorePointer(
        child: Opacity(
          opacity: hasMoved ? 1 : 0,
          child: CodeDot(size: _dot, color: _guesses.last.colors[place]),
        ),
      ),
    );
  }
}

/// A hidden color.
class _HiddenDot extends StatelessWidget {
  const _HiddenDot({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: Text(
        '؟',
        style: GamesStyles.display(size: 24, color: Colors.white),
      ),
    );
  }
}
