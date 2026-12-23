import 'package:flutter/widgets.dart';

import '../models/game_kind.dart';

/// Lets a game page open "how do we play?" again. The game's own clock
/// listens to [isOpen], and waits while it is open.
class PracticeHelp extends InheritedWidget {
  const PracticeHelp({
    super.key,
    required this.game,
    required this.buttonKey,
    required this.isOpen,
    required this.open,
    required super.child,
  });

  final GameKind game;

  /// The button in the game page. The practice shrinks into it.
  final GlobalKey buttonKey;

  final ValueNotifier<bool> isOpen;
  final VoidCallback open;

  static PracticeHelp? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PracticeHelp>();

  @override
  bool updateShouldNotify(PracticeHelp oldWidget) => oldWidget.isOpen != isOpen;
}
