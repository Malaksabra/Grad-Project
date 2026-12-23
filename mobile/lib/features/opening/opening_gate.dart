import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../child_profile/current_child.dart';
import '../child_profile/data/child_profile_storage.dart';
import 'opening_painter.dart';
import 'opening_road.dart';

/// Plays the opening scene each time the app starts, then shows [child].
///
/// The saved answers decide who walks in it: the boy, the girl, or only the
/// steps on the first launch, before the parents answered. A tap skips it.
class OpeningGate extends StatefulWidget {
  const OpeningGate({
    super.key,
    required this.storage,
    required this.child,
    this.onFinished,
  });

  final ChildProfileStorage storage;
  final Widget child;

  /// Runs once, when the scene ends or is skipped.
  final VoidCallback? onFinished;

  @override
  State<OpeningGate> createState() => _OpeningGateState();
}

class _OpeningGateState extends State<OpeningGate>
    with SingleTickerProviderStateMixin {
  static const Duration _fade = Duration(milliseconds: 400);

  /// How long the last picture stays when animations are turned off.
  static const Duration _stillTime = Duration(milliseconds: 1500);

  late final AnimationController _scene = AnimationController(
    vsync: this,
    // With "remove animations" on, a still picture is shown for its full time.
    animationBehavior: AnimationBehavior.preserve,
  );
  Animation<double> _seconds = const AlwaysStoppedAnimation(0);

  bool _isOver = false;
  bool _isGone = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      CurrentChild.instance.value = await widget.storage.read();
    } catch (_) {
      // Unreadable answers: only the steps play. The next page asks again.
    }
    if (!mounted) return;

    final total = CurrentChild.instance.value == null
        ? OpeningTimes.totalWithSteps
        : OpeningTimes.totalWithChild;
    final isCalm = MediaQuery.disableAnimationsOf(context);
    _scene.duration = isCalm
        ? _stillTime
        : Duration(milliseconds: (total * 1000).round());
    setState(() {
      _seconds = isCalm
          ? AlwaysStoppedAnimation(total)
          : _scene.drive(Tween(begin: 0, end: total));
    });
    // A tap stops the scene early, and then this never completes.
    _scene.forward().whenComplete(_finish);
  }

  void _finish() {
    if (!mounted || _isOver) return;
    _scene.stop();
    setState(() => _isOver = true);
    widget.onFinished?.call();
  }

  @override
  void dispose() {
    _scene.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_isOver) widget.child else const SizedBox.shrink(),
        if (!_isGone)
          IgnorePointer(
            ignoring: _isOver,
            child: AnimatedOpacity(
              opacity: _isOver ? 0 : 1,
              duration: _fade,
              onEnd: () => setState(() => _isGone = true),
              child: GestureDetector(
                onTap: _finish,
                child: Semantics(
                  label: AppConstants.appName,
                  child: CustomPaint(
                    painter: OpeningPainter(
                      seconds: _seconds,
                      gender: CurrentChild.instance.value?.gender,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
