/// The settings of one level of the "connect the circuit" game.
class CircuitLevel {
  const CircuitLevel({
    required this.size,
    required this.turnedTiles,
    required this.fillEmpty,
    required this.seconds,
  });

  /// The board is [size] x [size] tiles.
  final int size;

  /// How many tiles of the path start turned the wrong way. The child turns
  /// them back. If the path is shorter, all of its tiles are turned.
  final int turnedTiles;

  /// True: the tiles that are not on the path get pipes too, which do not
  /// help. False: they stay empty, so only the path shows (easier).
  final bool fillEmpty;

  /// The fixed time of the level, in seconds.
  final int seconds;

  int get tileCount => size * size;

  /// The three levels, from the easiest to the hardest.
  static const List<CircuitLevel> all = [
    CircuitLevel(size: 3, turnedTiles: 3, fillEmpty: false, seconds: 180),
    CircuitLevel(size: 4, turnedTiles: 6, fillEmpty: true, seconds: 240),
    CircuitLevel(size: 5, turnedTiles: 9, fillEmpty: true, seconds: 300),
  ];
}
