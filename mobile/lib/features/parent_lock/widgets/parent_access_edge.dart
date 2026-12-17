import 'package:flutter/material.dart';

import '../parent_lock_style.dart';
import '../parent_lock_texts.dart';
import '../require_parent_unlock.dart';

/// Wraps the child's page with a small tab on its side. Dragging the tab
/// inwards far enough asks for the parents' lock, and [onUnlocked] runs when
/// it matched.
///
/// A tap does nothing: only a deliberate drag opens it, so the child is less
/// likely to open the lock by chance. The lock still protects the parents'
/// area if they do.
class ParentAccessEdge extends StatelessWidget {
  const ParentAccessEdge({
    super.key,
    required this.child,
    required this.onUnlocked,
  });

  /// Lets tests find the tab.
  static const Key handleKey = ValueKey('parent-access-handle');

  final Widget child;
  final Future<void> Function() onUnlocked;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    // The tab sits on the end side: the left in Arabic. It is moved inside
    // the phone's back-swipe area, so dragging it does not close the app.
    final gestureInsets = MediaQuery.systemGestureInsetsOf(context);
    final edgeGap = isRtl ? gestureInsets.left : gestureInsets.right;
    return Stack(
      children: [
        child,
        PositionedDirectional(
          end: edgeGap,
          top: 0,
          bottom: 0,
          child: Center(child: _AccessHandle(onUnlocked: onUnlocked)),
        ),
      ],
    );
  }
}

class _AccessHandle extends StatefulWidget {
  const _AccessHandle({required this.onUnlocked});

  final Future<void> Function() onUnlocked;

  @override
  State<_AccessHandle> createState() => _AccessHandleState();
}

class _AccessHandleState extends State<_AccessHandle>
    with SingleTickerProviderStateMixin {
  // 0 = resting on the edge, 1 = dragged all the way in.
  late final AnimationController _pull = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );
  bool _isOpening = false;

  @override
  void dispose() {
    _pull.dispose();
    super.dispose();
  }

  // The tab is on the end side, so "inwards" is towards the start.
  double get _inwardSign =>
      Directionality.of(context) == TextDirection.rtl ? 1 : -1;

  void _onDragUpdate(DragUpdateDetails details) {
    if (_isOpening) return;
    final inward = details.delta.dx * _inwardSign;
    _pull.value += inward / ParentLockStyle.handleMaxDrag;
  }

  Future<void> _onDragEnd(DragEndDetails details) async {
    if (_isOpening) return;
    final isFarEnough =
        _pull.value * ParentLockStyle.handleMaxDrag >=
        ParentLockStyle.handleOpenDistance;
    // Slide back right away, so the tab is in place when the parents return.
    final slideBack = _pull.animateBack(0);
    if (isFarEnough) await _open();
    await slideBack;
  }

  Future<void> _open() async {
    _isOpening = true;
    try {
      final isUnlocked = await requireParentUnlock(context);
      if (isUnlocked && mounted) await widget.onUnlocked();
    } finally {
      _isOpening = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    // Screen readers cannot drag, so for them the tab is a normal button.
    // It still goes through the lock.
    return Semantics(
      button: true,
      label: ParentLockTexts.accessHandleLabel,
      onTap: _isOpening ? null : _open,
      excludeSemantics: true,
      child: GestureDetector(
        key: ParentAccessEdge.handleKey,
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: _onDragUpdate,
        onHorizontalDragEnd: _onDragEnd,
        child: AnimatedBuilder(
          animation: _pull,
          builder: (context, child) => Transform.translate(
            offset: Offset(
              _pull.value * ParentLockStyle.handleMaxDrag * _inwardSign,
              0,
            ),
            child: child,
          ),
          child: Container(
            width: ParentLockStyle.handleWidth,
            height: ParentLockStyle.handleHeight,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.35),
              borderRadius: BorderRadiusDirectional.horizontal(
                start: const Radius.circular(ParentLockStyle.handleWidth),
              ).resolve(Directionality.of(context)),
            ),
            child: Icon(
              isRtl ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
              color: colors.onPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
