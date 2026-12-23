import 'package:flutter/widgets.dart';

import '../games_images.dart';
import '../logic/memory_game.dart';
import '../widgets/filled_grid.dart';
import '../widgets/memory_card_view.dart';
import 'practice.dart';

/// Four cards. The hand turns two that differ (they turn back), then two
/// that are the same (they stay). Then the child turns two.
class MemoryPractice extends Practice {
  static const Duration _lookTime = Duration(milliseconds: 1300);

  List<MemoryCard> _cards = [];
  int? _first;
  bool _isWaiting = false;

  List<MemoryCard> get cards => List.unmodifiable(_cards);

  @override
  List<PracticeStep> get demo => const [
    PracticeStep('0'),
    PracticeStep('1', pause: Duration(milliseconds: 2000)),
    PracticeStep('0'),
    PracticeStep('3', pause: Duration(milliseconds: 1200)),
  ];

  @override
  void startDemo() => _deal([0, 1, 1, 0]);

  @override
  void startTry() => _deal([2, 3, 2, 3]);

  void _deal(List<int> fruits) {
    cancelLater();
    _cards = [
      for (var i = 0; i < fruits.length; i++)
        MemoryCard(id: i, image: GamesImages.fruits[fruits[i]]),
    ];
    _first = null;
    _isWaiting = false;
    notifyListeners();
  }

  @override
  bool get isDone => _cards.any((card) => card.isMatched);

  @override
  String? get hint {
    if (_isWaiting || isDone) return null;
    final first = _first;
    if (first == null) return '0';
    final twin = _cards.indexWhere(
      (card) => card.id != first && card.image == _cards[first].image,
    );
    return '$twin';
  }

  @override
  void tap(String id) {
    final card = _cards[int.parse(id)];
    if (_isWaiting || card.isFaceUp || card.isMatched) return;
    card.isFaceUp = true;
    final first = _first;
    if (first == null) {
      _first = card.id;
    } else if (_cards[first].image == card.image) {
      _cards[first].isMatched = card.isMatched = true;
      _first = null;
    } else {
      _isWaiting = true;
      later(_lookTime, () {
        _cards[first].isFaceUp = card.isFaceUp = false;
        _first = null;
        _isWaiting = false;
        notifyListeners();
      });
    }
    notifyListeners();
  }

  @override
  Size get boardSize => const Size(290, 330);

  @override
  Widget buildBoard(SpotBuilder spot, ValueChanged<String> onTap) => FilledGrid(
    columns: 2,
    itemCount: _cards.length,
    itemBuilder: (context, i) => spot(
      '$i',
      MemoryCardView(
        key: ValueKey('practice_card_$i'),
        card: _cards[i],
        onTap: () => onTap('$i'),
      ),
    ),
  );
}
