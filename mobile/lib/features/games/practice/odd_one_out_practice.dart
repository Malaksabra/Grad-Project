import 'package:flutter/widgets.dart';

import '../games_images.dart';
import '../logic/odd_one_out_game.dart';
import '../widgets/filled_grid.dart';
import '../widgets/odd_item_view.dart';
import 'practice.dart';

/// Three pictures, one of another kind. The hand looks at each one and taps
/// the different one. Then the child does it with other pictures.
class OddOneOutPractice extends Practice {
  List<OddItem> _items = [];

  List<OddItem> get items => List.unmodifiable(_items);

  @override
  List<PracticeStep> get demo => const [
    PracticeStep('0', taps: false),
    PracticeStep('1', taps: false),
    PracticeStep('2', pause: Duration(milliseconds: 1500)),
  ];

  @override
  void startDemo() => _show([
    OddItem(image: GamesImages.fruits[0], isOdd: false),
    OddItem(image: GamesImages.fruits[1], isOdd: false),
    OddItem(image: GamesImages.vegetables[0], isOdd: true),
  ]);

  @override
  void startTry() => _show([
    OddItem(image: GamesImages.vegetables[1], isOdd: true),
    OddItem(image: GamesImages.fruits[2], isOdd: false),
    OddItem(image: GamesImages.fruits[3], isOdd: false),
  ]);

  void _show(List<OddItem> items) {
    _items = items;
    notifyListeners();
  }

  @override
  bool get isDone => _items.any((item) => item.isCorrectPick);

  @override
  String? get hint =>
      isDone ? null : '${_items.indexWhere((item) => item.isOdd)}';

  @override
  void tap(String id) {
    if (isDone) return;
    final item = _items[int.parse(id)];
    if (item.isOdd) {
      item.isCorrectPick = true;
    } else {
      item.isWrongPick = true;
    }
    notifyListeners();
  }

  @override
  Size get boardSize => const Size(300, 330);

  @override
  Widget buildBoard(SpotBuilder spot, ValueChanged<String> onTap) => FilledGrid(
    columns: 2,
    itemCount: _items.length,
    itemBuilder: (context, i) => spot(
      '$i',
      OddItemView(
        key: ValueKey('practice_item_$i'),
        item: _items[i],
        onTap: () => onTap('$i'),
      ),
    ),
  );
}
