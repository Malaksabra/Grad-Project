import 'package:flutter/material.dart';

import '../communication_colors.dart';
import '../communication_texts.dart';

/// Closes only after a long press, so the child cannot close the page by
/// accident (requirement 6.3). It fills up while it is held.
class HoldToCloseButton extends StatefulWidget {
  const HoldToCloseButton({super.key, required this.onClosed});

  final VoidCallback onClosed;

  static const Duration holdDuration = Duration(seconds: 2);

  @override
  State<HoldToCloseButton> createState() => _HoldToCloseButtonState();
}

class _HoldToCloseButtonState extends State<HoldToCloseButton>
    with SingleTickerProviderStateMixin {
  static const double _minHeight = 64;
  static const double _radius = 32;
  static const double _borderWidth = 2;
  static const double _padding = 12;

  late final AnimationController _hold =
      AnimationController(
        vsync: this,
        duration: HoldToCloseButton.holdDuration,
        // Flutter shortens animations when the phone removes them, and then
        // a quick tap would close the page.
        animationBehavior: AnimationBehavior.preserve,
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed) widget.onClosed();
      });

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(_radius);

    return Semantics(
      button: true,
      onLongPress: widget.onClosed,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _hold.forward(from: 0),
        onTapUp: (_) => _hold.reset(),
        onTapCancel: _hold.reset,
        child: Container(
          constraints: const BoxConstraints(minHeight: _minHeight),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: borderRadius,
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: borderRadius,
            border: Border.all(
              color: CommunicationColors.edge,
              width: _borderWidth,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _hold,
                  builder: (context, _) => FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: _hold.value,
                    child: const ColoredBox(
                      color: CommunicationColors.background,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(_padding),
                child: Text(
                  CommunicationTexts.holdToClose,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: CommunicationColors.text,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
