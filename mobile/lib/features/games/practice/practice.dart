import 'dart:async';

import 'package:flutter/widgets.dart';

/// Marks [child] as a place the hand can point to, named [id].
typedef SpotBuilder = Widget Function(String id, Widget child);

/// One move of the hand while it shows the child how to play.
class PracticeStep {
  const PracticeStep(
    this.spot, {
    this.pause = const Duration(milliseconds: 700),
    this.taps = true,
  });

  /// Where the hand goes.
  final String spot;

  /// How long the hand waits after the move, so the child sees the result.
  final Duration pause;

  /// False: the hand only points, without tapping.
  final bool taps;
}

/// A tiny round that teaches one game by doing it. First the hand plays
/// [demo] and the child watches, then the child does it himself.
///
/// It has a board of its own and never touches the real game: nothing here
/// is counted as right or wrong, and no clock runs.
abstract class Practice extends ChangeNotifier {
  Timer? _timer;

  /// The moves the hand shows.
  List<PracticeStep> get demo;

  /// Prepares the board for the hand.
  void startDemo();

  /// Prepares the board for the child.
  void startTry();

  /// What the hand suggests to the child now. Null while something moves.
  String? get hint;

  /// True after the child did the move once.
  bool get isDone;

  /// The hand or the child tapped the spot [id].
  void tap(String id);

  /// The size the board is drawn at. The page scales it to fit the screen.
  Size get boardSize;

  Widget buildBoard(SpotBuilder spot, ValueChanged<String> onTap);

  /// Runs [action] after [delay]. A new call replaces the one waiting.
  @protected
  void later(Duration delay, VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  @protected
  void cancelLater() => _timer?.cancel();

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
