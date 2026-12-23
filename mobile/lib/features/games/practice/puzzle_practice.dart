import 'package:flutter/material.dart';

import '../games_images.dart';
import '../widgets/puzzle_piece_view.dart';
import 'practice.dart';

/// A picture of four pieces whose first two are in each other's place. The
/// hand swaps them, then the child swaps any two, right or wrong.
class PuzzlePractice extends Practice {
  static const int _side = 2;
  static const double _gap = 6;
  static const Duration _slide = Duration(milliseconds: 550);

  /// The piece at each position.
  List<int> _pieces = [];
  int? _selected;
  bool _swapped = false;

  List<int> get pieces => List.unmodifiable(_pieces);

  @override
  List<PracticeStep> get demo => const [
    PracticeStep('0', pause: Duration(milliseconds: 800)),
    PracticeStep('1', pause: Duration(milliseconds: 1500)),
  ];

  @override
  void startDemo() => _start();

  @override
  void startTry() => _start();

  void _start() {
    _pieces = [1, 0, 2, 3];
    _selected = null;
    _swapped = false;
    notifyListeners();
  }

  @override
  bool get isDone => _swapped;

  @override
  String? get hint {
    if (isDone) return null;
    return _selected == 0 ? '1' : '0';
  }

  @override
  void tap(String id) {
    final position = int.parse(id);
    final selected = _selected;
    if (selected == null) {
      _selected = position;
    } else {
      _selected = null;
      if (selected != position) {
        final moved = _pieces[selected];
        _pieces[selected] = _pieces[position];
        _pieces[position] = moved;
        _swapped = true;
      }
    }
    notifyListeners();
  }

  @override
  Size get boardSize => const Size(280, 350);

  // The pieces slide to their new place, so the child sees the swap. The
  // chosen piece is pressed in a little.
  @override
  Widget buildBoard(SpotBuilder spot, ValueChanged<String> onTap) {
    final width = (boardSize.width - _gap) / _side;
    final height = (boardSize.height - _gap) / _side;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          for (var piece = 0; piece < _pieces.length; piece++)
            _buildPiece(piece, _pieces.indexOf(piece), width, height, onTap),
          // The hand points to the places, which do not move.
          for (var position = 0; position < _pieces.length; position++)
            Positioned(
              left: position % _side * (width + _gap),
              top: position ~/ _side * (height + _gap),
              width: width,
              height: height,
              child: IgnorePointer(
                child: spot('$position', const SizedBox.expand()),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPiece(
    int piece,
    int position,
    double width,
    double height,
    ValueChanged<String> onTap,
  ) {
    return AnimatedPositioned(
      key: ValueKey('practice_piece_$piece'),
      duration: _slide,
      curve: Curves.easeInOut,
      left: position % _side * (width + _gap),
      top: position ~/ _side * (height + _gap),
      width: width,
      height: height,
      child: AnimatedScale(
        scale: _selected == position ? 0.93 : 1,
        duration: const Duration(milliseconds: 200),
        child: PuzzlePieceView(
          image: GamesImages.practicePuzzle,
          row: piece ~/ _side,
          column: piece % _side,
          rows: _side,
          columns: _side,
          isSelected: _selected == position,
          onTap: () => onTap('$position'),
        ),
      ),
    );
  }
}
