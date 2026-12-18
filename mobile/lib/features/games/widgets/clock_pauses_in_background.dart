import 'dart:async';

import 'package:flutter/widgets.dart';

/// Stops a page's one-second clock while the app is not in front (a call,
/// the home button, another app), and starts it again when the child comes
/// back, so no time passes meanwhile (requirement 17.2).
///
/// The page gives its clock through [clock] and how to start it again
/// through [startClock]. Only a clock that was running is started again.
mixin ClockPausesInBackground<T extends StatefulWidget> on State<T> {
  AppLifecycleListener? _lifecycle;
  bool _isPausedByApp = false;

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
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }

  void _onAppStateChanged(AppLifecycleState state) {
    if (!mounted) return;
    if (state == AppLifecycleState.resumed) {
      if (_isPausedByApp) {
        _isPausedByApp = false;
        startClock();
      }
    } else if (clock?.isActive ?? false) {
      clock!.cancel();
      _isPausedByApp = true;
    }
  }
}
