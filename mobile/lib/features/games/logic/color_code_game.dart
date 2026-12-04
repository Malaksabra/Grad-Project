import 'dart:math';

/// What one color of a guess tells the child.
enum Hint {
  /// The right color in the right place.
  right,

  /// This color is in the code, but in another place.
  elsewhere,

  /// This color is not in the code (or not that many times).
  missing,
}

/// One guess the child confirmed, with a hint under each color.
class Guess {
  const Guess(this.colors, this.hints);

  /// Color numbers, from 0.
  final List<int> colors;
  final List<Hint> hints;

  int get rightCount => hints.where((h) => h == Hint.right).length;
}

/// What happened after the child did something.
enum CodeAction {
  /// Nothing changed: the game is over, the row is full or empty, or the
  /// row is not full yet when confirming.
  ignored,

  /// A color was put in the row, or taken out of it.
  changed,

  /// The guess was checked, and it is not the code.
  checked,

  /// The guess is the code.
  solved,

  /// The guess was wrong and it was the last one.
  outOfGuesses,
}

enum ColorCodeStatus { playing, won, outOfGuesses, timeUp }

/// The rules of the "guess the color code" game. A row of colors is hidden.
/// The child fills a row with colors and confirms it, and gets a hint under
/// each color. It has no widgets and no texts, so it can be tested alone.
/// The screen owns the real timer and calls [tick] every second.
class ColorCodeGame {
  ColorCodeGame({
    required this.codeLength,
    required this.colorCount,
    required this.allowRepeats,
    required this.attempts,
    required this.seconds,
    Random? random,
  }) : _random = random ?? Random() {
    if (codeLength < 2) {
      throw ArgumentError.value(codeLength, 'codeLength', 'at least 2');
    }
    if (!allowRepeats && colorCount < codeLength) {
      throw ArgumentError('without repeats, there must be enough colors');
    }
    if (colorCount < 2) {
      throw ArgumentError.value(colorCount, 'colorCount', 'at least 2');
    }
    if (attempts < 1) {
      throw ArgumentError.value(attempts, 'attempts', 'at least 1');
    }
    if (seconds < 1) {
      throw ArgumentError.value(seconds, 'seconds', 'must be at least 1');
    }
    _deal();
  }

  final int codeLength;
  final int colorCount;
  final bool allowRepeats;
  final int attempts;

  /// The full time of the game, in seconds.
  final int seconds;

  final Random _random;

  List<int> _code = [];
  final List<Guess> _guesses = [];
  final List<int> _row = [];

  bool _started = false;
  ColorCodeStatus _status = ColorCodeStatus.playing;
  int _remaining = 0;

  /// The hidden colors. The screen shows them only when the game is over.
  List<int> get code => List.unmodifiable(_code);

  List<Guess> get guesses => List.unmodifiable(_guesses);

  /// The colors of the row being filled.
  List<int> get row => List.unmodifiable(_row);

  bool get isRowFull => _row.length == codeLength;
  int get guessesLeft => attempts - _guesses.length;

  ColorCodeStatus get status => _status;
  int get remainingSeconds => _remaining;

  /// The clock starts when the child puts the first color.
  bool get hasStarted => _started;

  /// From 1.0 (full time) down to 0.0 (time is up), for the time bar.
  double get remainingFraction => _remaining / seconds;

  /// Puts [color] in the next empty place of the row.
  CodeAction addColor(int color) {
    RangeError.checkValueInInterval(color, 0, colorCount - 1, 'color');
    if (_status != ColorCodeStatus.playing || isRowFull) {
      return CodeAction.ignored;
    }
    _started = true;
    _row.add(color);
    return CodeAction.changed;
  }

  /// Takes the color at [place] out of the row. The colors after it move
  /// back one place.
  CodeAction removeAt(int place) {
    if (_status != ColorCodeStatus.playing ||
        place < 0 ||
        place >= _row.length) {
      return CodeAction.ignored;
    }
    _row.removeAt(place);
    return CodeAction.changed;
  }

  /// Checks the full row against the code.
  CodeAction confirm() {
    if (_status != ColorCodeStatus.playing || !isRowFull) {
      return CodeAction.ignored;
    }
    final guess = Guess(List.of(_row), hintsFor(_code, _row));
    _guesses.add(guess);
    _row.clear();
    if (guess.rightCount == codeLength) {
      _status = ColorCodeStatus.won;
      return CodeAction.solved;
    }
    if (guessesLeft == 0) {
      _status = ColorCodeStatus.outOfGuesses;
      return CodeAction.outOfGuesses;
    }
    return CodeAction.checked;
  }

  /// The hint under each color of [guess]. Right places count first. Then a
  /// color is "elsewhere" only as many times as it is still in the code, so
  /// a color hidden once never gets two "elsewhere" hints.
  static List<Hint> hintsFor(List<int> code, List<int> guess) {
    final hints = List.filled(guess.length, Hint.missing);
    final left = <int, int>{};
    for (var i = 0; i < guess.length; i++) {
      if (guess[i] == code[i]) {
        hints[i] = Hint.right;
      } else {
        left[code[i]] = (left[code[i]] ?? 0) + 1;
      }
    }
    for (var i = 0; i < guess.length; i++) {
      if (hints[i] == Hint.right) continue;
      final count = left[guess[i]] ?? 0;
      if (count > 0) {
        hints[i] = Hint.elsewhere;
        left[guess[i]] = count - 1;
      }
    }
    return hints;
  }

  /// One second passed. Does nothing before the first color or after the end.
  void tick() {
    if (_status != ColorCodeStatus.playing || !_started) return;
    _remaining--;
    if (_remaining <= 0) {
      _remaining = 0;
      _status = ColorCodeStatus.timeUp;
    }
  }

  /// Starts a new round with a new code and the full time.
  void restart() => _deal();

  /// The round as plain data, to continue it later with [restore]. Null when
  /// there is nothing to keep: the round is over or not started.
  Map<String, Object?>? snapshot() {
    if (_status != ColorCodeStatus.playing || !_started) return null;
    return {
      'code': List.of(_code),
      'guesses': [for (final guess in _guesses) List.of(guess.colors)],
      'row': List.of(_row),
      'remaining': _remaining,
    };
  }

  /// Continues a round saved by [snapshot]. Returns false, and changes
  /// nothing, if it does not fit this game.
  bool restore(Map<String, Object?> saved) {
    bool isColors(Object? value, {required bool full}) =>
        value is List &&
        (full ? value.length == codeLength : value.length < codeLength) &&
        value.every((c) => c is int && c >= 0 && c < colorCount);

    final code = saved['code'];
    final guesses = saved['guesses'];
    final row = saved['row'];
    final remaining = saved['remaining'];
    if (!isColors(code, full: true) ||
        !isColors(row, full: false) ||
        guesses is! List ||
        guesses.length >= attempts ||
        !guesses.every((g) => isColors(g, full: true)) ||
        remaining is! int ||
        remaining < 1 ||
        remaining > seconds) {
      return false;
    }
    final hidden = (code as List).cast<int>();
    if (!allowRepeats && hidden.toSet().length != hidden.length) return false;
    final rows = [for (final g in guesses) (g as List).cast<int>()];
    // A saved round never already holds the answer.
    if (rows.any((g) => _same(g, hidden))) return false;

    _code = List.of(hidden);
    _guesses
      ..clear()
      ..addAll([for (final g in rows) Guess(List.of(g), hintsFor(_code, g))]);
    _row
      ..clear()
      ..addAll((row as List).cast<int>());
    _status = ColorCodeStatus.playing;
    _started = true;
    _remaining = remaining;
    return true;
  }

  static bool _same(List<int> a, List<int> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _deal() {
    if (allowRepeats) {
      _code = [
        for (var i = 0; i < codeLength; i++) _random.nextInt(colorCount),
      ];
    } else {
      _code = (List.generate(
        colorCount,
        (i) => i,
      )..shuffle(_random)).take(codeLength).toList();
    }
    _guesses.clear();
    _row.clear();
    _started = false;
    _status = ColorCodeStatus.playing;
    _remaining = seconds;
  }
}
