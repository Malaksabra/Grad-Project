import 'dart:async';

import 'package:flutter/widgets.dart';

import '../practice/practice_help.dart';

/// Stops a page's one-second clock while the app is not in front (a call,
/// the home button, another app), and starts it again when the child comes
/// back, so no time passes meanwhile (requirement 17.2). It also waits while
/// "how do we play?" is open over a game (see [PracticeHelp]).
///
/// The page gives its clock through [clock] and how to start it again
/// through [startClock]. Only a clock that was running is started again.
mixin ClockPausesInBackground<T extends StatefulWidget> on State<T> {
  AppLifecycleListener? _lifecycle;
  ValueNotifier<bool>? _help;

  // Why the clock waits now. It runs again when no reason is left.
  final Set<_PauseReason> _pauses = {};
  bool _wasRunning = false;

  /// The page's running clock, or null.
  Timer? get clock;

  /// Starts the page's clock again after a pause.
  void startClock();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: _onAppStateChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final help = PracticeHelp.maybeOf(context)?.isOpen;
    if (help == _help) return;
    _help?.removeListener(_onHelpChanged);
    _help = help?..addListener(_onHelpChanged);
  }

  @override
  void dispose() {
    _help?.removeListener(_onHelpChanged);
    _lifecycle?.dispose();
    super.dispose();
  }

  void _onAppStateChanged(AppLifecycleState state) {
    if (!mounted) return;
    _setPaused(_PauseReason.app, state != AppLifecycleState.resumed);
  }

  void _onHelpChanged() => pauseForHelp(_help!.value);

  /// Stops the clock while the help is open, and starts it again after.
  void pauseForHelp(bool isOpen) => _setPaused(_PauseReason.help, isOpen);

  void _setPaused(_PauseReason reason, bool isPaused) {
    if (isPaused) {
      _pauses.add(reason);
      if (clock?.isActive ?? false) {
        clock!.cancel();
        _wasRunning = true;
      }
    } else if (_pauses.remove(reason) && _pauses.isEmpty && _wasRunning) {
      _wasRunning = false;
      startClock();
    }
  }
}

enum _PauseReason { app, help }
