import 'dart:math';

import 'package:flutter/foundation.dart';

/// The four sides of a tile, as bits, so a tile's pipes fit in one number.
class Side {
  const Side._();

  static const int north = 1;
  static const int east = 2;
  static const int south = 4;
  static const int west = 8;

  static const List<int> all = [north, east, south, west];

  /// The side that faces [side] on the next tile.
  static int opposite(int side) => switch (side) {
    north => south,
    east => west,
    south => north,
    _ => east,
  };
}

/// What a tile holds.
enum TileKind {
  /// Nothing. It cannot be turned.
  empty,

  /// A straight pipe, from one side to the opposite side.
  straight,

  /// A bent pipe, between two sides next to each other.
  corner,

  /// Where the power comes from. It cannot be turned.
  start,

  /// The lamp to light. It cannot be turned.
  end,
}

class CircuitTile {
  CircuitTile(this.kind, this.turns);

  final TileKind kind;

  /// Quarter turns clockwise, from 0 to 3.
  int turns;

  bool get canTurn => kind == TileKind.straight || kind == TileKind.corner;

  /// The sides this tile's pipe reaches, as [Side] bits.
  int get sides => CircuitGame.turn(_baseSides(kind), turns);

  static int _baseSides(TileKind kind) => switch (kind) {
    TileKind.empty => 0,
    TileKind.straight => Side.north | Side.south,
    TileKind.corner => Side.north | Side.east,
    // The start and end point north before they are turned.
    TileKind.start || TileKind.end => Side.north,
  };
}

/// What happened after the child tapped a tile.
enum CircuitTapOutcome {
  /// Nothing changed: the game is over, or this tile cannot turn.
  ignored,

  /// The tile turned, and the lamp is still off.
  turned,

  /// The tile turned, and the power reaches the lamp.
  solved,
}

enum CircuitStatus { playing, won, timeUp }

/// The rules of the "connect the circuit" game. A path of pipes goes from the
/// start to the lamp, but some of its tiles are turned the wrong way. The
/// child taps a tile to turn it a quarter turn clockwise, until the power
/// reaches the lamp. Tiles reached by the power light up along the way.
///
/// It has no widgets and no texts, so it can be tested alone. The screen owns
/// the real timer and calls [tick] every second. Tiles are numbered row by
/// row, from 0.
class CircuitGame {
  CircuitGame({
    required this.size,
    required this.turnedTiles,
    required this.fillEmpty,
    required this.seconds,
    Random? random,
  }) : _random = random ?? Random() {
    if (size < 2) {
      throw ArgumentError.value(size, 'size', 'must be at least 2');
    }
    if (turnedTiles < 1) {
      throw ArgumentError.value(turnedTiles, 'turnedTiles', 'at least 1');
    }
    if (seconds < 1) {
      throw ArgumentError.value(seconds, 'seconds', 'must be at least 1');
    }
    _deal();
  }

  final int size;
  final int turnedTiles;
  final bool fillEmpty;

  /// The full time of the game, in seconds.
  final int seconds;

  final Random _random;

  List<CircuitTile> _tiles = [];
  int _start = 0;
  int _end = 0;
  Set<int> _powered = {};
  Map<int, int> _solution = {};

  bool _started = false;
  CircuitStatus _status = CircuitStatus.playing;
  int _remaining = 0;

  int get tileCount => size * size;
  CircuitTile tileAt(int index) => _tiles[index];
  int get startIndex => _start;
  int get endIndex => _end;

  /// For each tile of the path, the sides it reaches when turned the right
  /// way. Empty after [restore].
  @visibleForTesting
  Map<int, int> get solution => Map.unmodifiable(_solution);

  /// True if the power reaches the tile at [index].
  bool isPowered(int index) => _powered.contains(index);

  CircuitStatus get status => _status;
  int get remainingSeconds => _remaining;

  /// The clock starts when the child turns the first tile.
  bool get hasStarted => _started;

  /// From 1.0 (full time) down to 0.0 (time is up), for the time bar.
  double get remainingFraction => _remaining / seconds;

  /// Turns [sides] a quarter turn clockwise, [turns] times.
  static int turn(int sides, int turns) {
    var result = sides;
    for (var i = 0; i < turns % 4; i++) {
      result = ((result << 1) | (result >> 3)) & 15;
    }
    return result;
  }

  CircuitTapOutcome tap(int index) {
    RangeError.checkValidIndex(index, _tiles);
    final tile = _tiles[index];
    if (_status != CircuitStatus.playing || !tile.canTurn) {
      return CircuitTapOutcome.ignored;
    }
    _started = true;
    tile.turns = (tile.turns + 1) % 4;
    _updatePower();
    if (_powered.contains(_end)) {
      _status = CircuitStatus.won;
      return CircuitTapOutcome.solved;
    }
    return CircuitTapOutcome.turned;
  }

  /// One second passed. Does nothing before the first tap or after the end.
  void tick() {
    if (_status != CircuitStatus.playing || !_started) return;
    _remaining--;
    if (_remaining <= 0) {
      _remaining = 0;
      _status = CircuitStatus.timeUp;
    }
  }

  /// Starts a new round with a new path and the full time.
  void restart() => _deal();

  /// The round as plain data, to continue it later with [restore]. Null when
  /// there is nothing to keep: the round is over or not started.
  Map<String, Object?>? snapshot() {
    if (_status != CircuitStatus.playing || !_started) return null;
    return {
      'kinds': [for (final tile in _tiles) tile.kind.name],
      'turns': [for (final tile in _tiles) tile.turns],
      'remaining': _remaining,
    };
  }

  /// Continues a round saved by [snapshot]. Returns false, and changes
  /// nothing, if it does not fit this game.
  bool restore(Map<String, Object?> saved) {
    final kinds = saved['kinds'];
    final turns = saved['turns'];
    final remaining = saved['remaining'];
    if (kinds is! List ||
        turns is! List ||
        remaining is! int ||
        kinds.length != tileCount ||
        turns.length != tileCount ||
        remaining < 1 ||
        remaining > seconds ||
        turns.any((t) => t is! int || t < 0 || t > 3)) {
      return false;
    }
    final tiles = <CircuitTile>[];
    for (var i = 0; i < tileCount; i++) {
      final kind = TileKind.values.where((k) => k.name == kinds[i]);
      if (kind.isEmpty) return false;
      tiles.add(CircuitTile(kind.single, turns[i] as int));
    }
    final starts = [
      for (var i = 0; i < tileCount; i++)
        if (tiles[i].kind == TileKind.start) i,
    ];
    final ends = [
      for (var i = 0; i < tileCount; i++)
        if (tiles[i].kind == TileKind.end) i,
    ];
    if (starts.length != 1 || ends.length != 1) return false;
    final powered = _powerFrom(tiles, starts.single);
    // A saved round is never already solved.
    if (powered.contains(ends.single)) return false;

    _tiles = tiles;
    _start = starts.single;
    _end = ends.single;
    _powered = powered;
    _solution = {};
    _status = CircuitStatus.playing;
    _started = true;
    _remaining = remaining;
    return true;
  }

  // ---- Building a board ----

  int? _neighbour(int index, int side) {
    final row = index ~/ size;
    final column = index % size;
    return switch (side) {
      Side.north => row > 0 ? index - size : null,
      Side.south => row < size - 1 ? index + size : null,
      Side.east => column < size - 1 ? index + 1 : null,
      _ => column > 0 ? index - 1 : null,
    };
  }

  int _sideTowards(int from, int to) =>
      Side.all.firstWhere((side) => _neighbour(from, side) == to);

  // A tile of [kind] turned so that it reaches exactly [sides].
  CircuitTile _tileFor(TileKind kind, int sides) {
    for (var turns = 0; turns < 4; turns++) {
      final tile = CircuitTile(kind, turns);
      if (tile.sides == sides) return tile;
    }
    throw StateError('no turn of $kind reaches $sides');
  }

  // A random path between the left and the right column, found with a
  // depth-first walk that never visits a tile twice.
  List<int> _randomPath() {
    final start = _random.nextInt(size) * size;
    final end = _random.nextInt(size) * size + size - 1;
    final visited = <int>{start};
    final path = <int>[start];
    while (path.last != end) {
      final options = [
        for (final side in Side.all)
          if (_neighbour(path.last, side) case final next?)
            if (!visited.contains(next)) next,
      ]..shuffle(_random);
      if (options.isEmpty) {
        path.removeLast();
      } else {
        visited.add(options.first);
        path.add(options.first);
      }
    }
    return path;
  }

  void _deal() {
    // A few tries to find a path long enough for the turned tiles, keeping
    // the longest one.
    var path = _randomPath();
    for (var i = 0; i < 20 && path.length - 2 < turnedTiles; i++) {
      final other = _randomPath();
      if (other.length > path.length) path = other;
    }

    final solution = <int, int>{};
    final tiles = List.generate(
      tileCount,
      (_) => CircuitTile(TileKind.empty, 0),
    );
    for (var i = 0; i < path.length; i++) {
      final here = path[i];
      var sides = 0;
      if (i > 0) sides |= _sideTowards(here, path[i - 1]);
      if (i < path.length - 1) sides |= _sideTowards(here, path[i + 1]);
      final kind = i == 0
          ? TileKind.start
          : i == path.length - 1
          ? TileKind.end
          : (sides == (Side.north | Side.south) ||
                sides == (Side.east | Side.west))
          ? TileKind.straight
          : TileKind.corner;
      tiles[here] = _tileFor(kind, sides);
      solution[here] = sides;
    }

    if (fillEmpty) {
      for (var i = 0; i < tiles.length; i++) {
        if (tiles[i].kind != TileKind.empty) continue;
        tiles[i] = CircuitTile(
          _random.nextBool() ? TileKind.straight : TileKind.corner,
          _random.nextInt(4),
        );
      }
    }

    // Turn some tiles of the path the wrong way.
    final middle = path.sublist(1, path.length - 1)..shuffle(_random);
    for (final index in middle.take(turnedTiles)) {
      final tile = tiles[index];
      final right = tile.sides;
      // A straight pipe looks the same after a half turn, so pick a turn
      // that really changes it.
      do {
        tile.turns = (tile.turns + 1 + _random.nextInt(3)) % 4;
      } while (tile.sides == right);
    }

    _tiles = tiles;
    _solution = solution;
    _start = path.first;
    _end = path.last;
    _updatePower();
    // Pipes around the path could still light the lamp: try again.
    if (_powered.contains(_end)) return _deal();

    _started = false;
    _status = CircuitStatus.playing;
    _remaining = seconds;
  }

  // Follows the pipes from the start. Two tiles are joined only when both
  // reach the side they share.
  void _updatePower() => _powered = _powerFrom(_tiles, _start);

  Set<int> _powerFrom(List<CircuitTile> tiles, int start) {
    final powered = <int>{start};
    final waiting = [start];
    while (waiting.isNotEmpty) {
      final here = waiting.removeLast();
      final sides = tiles[here].sides;
      for (final side in Side.all) {
        if (sides & side == 0) continue;
        final next = _neighbour(here, side);
        if (next == null || powered.contains(next)) continue;
        if (tiles[next].sides & Side.opposite(side) == 0) continue;
        powered.add(next);
        waiting.add(next);
      }
    }
    return powered;
  }
}
