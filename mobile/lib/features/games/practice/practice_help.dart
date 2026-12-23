import 'package:flutter/widgets.dart';

/// Lets a game page open "how do we play?" again. The game's own clock
/// listens to [isOpen], and waits while it is open.
class PracticeHelp extends InheritedWidget {
  const PracticeHelp({
    super.key,
    required this.isOpen,
    required this.open,
    required super.child,
  });

  final ValueNotifier<bool> isOpen;
  final VoidCallback open;

  static PracticeHelp? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PracticeHelp>();

  @override
  bool updateShouldNotify(PracticeHelp oldWidget) => oldWidget.isOpen != isOpen;
}
