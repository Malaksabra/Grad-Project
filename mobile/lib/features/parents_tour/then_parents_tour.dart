import 'package:flutter/material.dart';

import 'screens/parents_tour_screen.dart';

/// Shows [before] first, then the parents' tour, then calls [onDone].
///
/// The first-launch steps give one page after the child's questions, so this
/// adds the tour behind it without changing that page. It only runs in that
/// first launch, which is why the tour is shown once and needs no saving.
class ThenParentsTour extends StatefulWidget {
  const ThenParentsTour({
    super.key,
    required this.before,
    required this.onDone,
  });

  final Widget Function(VoidCallback onBeforeDone) before;
  final VoidCallback onDone;

  @override
  State<ThenParentsTour> createState() => _ThenParentsTourState();
}

class _ThenParentsTourState extends State<ThenParentsTour> {
  bool _isTourShown = false;

  @override
  Widget build(BuildContext context) {
    if (_isTourShown) return ParentsTourScreen(onDone: widget.onDone);
    return widget.before(() => setState(() => _isTourShown = true));
  }
}
