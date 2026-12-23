import 'package:flutter/widgets.dart';

import '../logic/circuit_game.dart';
import '../widgets/circuit_tile_view.dart';
import 'practice.dart';

/// Two tiles between the power and the lamp, one quarter turn away from the
/// right way each. The hand turns them and the lamp lights, then the child.
class CircuitPractice extends Practice {
  static const int _columns = 3;
  static const int _rows = 2;
  static const double _tile = 100;
  static const double _gap = 6;
  static const int _straight = 1;
  static const int _corner = 2;

  late CircuitGame _game;
  List<int> _spins = [];
  int _board = 0;

  bool get isLampOn => _game.status == CircuitStatus.won;

  @override
  List<PracticeStep> get demo => const [
    PracticeStep('$_straight', pause: Duration(milliseconds: 1000)),
    PracticeStep('$_corner', pause: Duration(milliseconds: 1700)),
  ];

  @override
  void startDemo() => _start();

  @override
  void startTry() => _start();

  void _start() {
    // The real game with a fixed board. Its last row stays empty, so it is
    // not drawn.
    _game = CircuitGame(
      size: _columns,
      turnedTiles: 1,
      fillEmpty: false,
      seconds: 1,
    );
    final kinds = List.filled(_game.tileCount, TileKind.empty.name);
    final turns = List.filled(_game.tileCount, 0);
    kinds[0] = TileKind.start.name;
    turns[0] = 1; // The power goes out to the right.
    kinds[_straight] = TileKind.straight.name;
    kinds[_corner] = TileKind.corner.name;
    turns[_corner] = 1;
    kinds[_columns + _corner] = TileKind.end.name;
    final fits = _game.restore({
      'kinds': kinds,
      'turns': turns,
      'remaining': 1,
    });
    assert(fits, 'the practice board must fit the game');
    _spins = [for (var i = 0; i < _game.tileCount; i++) _game.tileAt(i).turns];
    _board++;
    notifyListeners();
  }

  @override
  bool get isDone => isLampOn;

  @override
  String? get hint {
    if (isDone) return null;
    return _game.isPowered(_straight) ? '$_corner' : '$_straight';
  }

  @override
  void tap(String id) {
    final index = int.parse(id);
    if (_game.tap(index) == CircuitTapOutcome.ignored) return;
    _spins[index]++;
    notifyListeners();
  }

  @override
  Size get boardSize => const Size(
    _tile * _columns + _gap * (_columns - 1),
    _tile * _rows + _gap * (_rows - 1),
  );

  @override
  Widget buildBoard(SpotBuilder spot, ValueChanged<String> onTap) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Wrap(
        spacing: _gap,
        runSpacing: _gap,
        children: [
          for (var i = 0; i < _columns * _rows; i++)
            SizedBox.square(
              dimension: _tile,
              child: spot(
                '$i',
                CircuitTileView(
                  key: ValueKey('practice_tile_$i'),
                  kind: _game.tileAt(i).kind,
                  spins: _spins[i],
                  board: _board,
                  isPowered: _game.isPowered(i),
                  onTap: _game.tileAt(i).canTurn ? () => onTap('$i') : null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
