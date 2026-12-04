/// The settings of one level of the "guess the color code" game.
class ColorCodeLevel {
  const ColorCodeLevel({
    required this.codeLength,
    required this.colors,
    required this.allowRepeats,
    required this.attempts,
    required this.seconds,
  });

  /// How many colors are hidden in the code.
  final int codeLength;

  /// How many colors the child can choose from.
  final int colors;

  /// True if the same color can be hidden more than once (harder).
  final bool allowRepeats;

  /// How many guesses the child has.
  final int attempts;

  /// The fixed time of the level, in seconds.
  final int seconds;

  /// The three levels, from the easiest to the hardest.
  static const List<ColorCodeLevel> all = [
    ColorCodeLevel(
      codeLength: 3,
      colors: 4,
      allowRepeats: false,
      attempts: 8,
      seconds: 240,
    ),
    ColorCodeLevel(
      codeLength: 4,
      colors: 5,
      allowRepeats: false,
      attempts: 8,
      seconds: 300,
    ),
    ColorCodeLevel(
      codeLength: 4,
      colors: 6,
      allowRepeats: true,
      attempts: 7,
      seconds: 360,
    ),
  ];
}
