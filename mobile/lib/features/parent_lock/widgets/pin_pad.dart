import 'package:flutter/material.dart';

import '../parent_lock_style.dart';
import '../parent_lock_texts.dart';

/// The number keys for typing a PIN.
class PinPad extends StatelessWidget {
  const PinPad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    this.isEnabled = true,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final bool isEnabled;

  static const List<List<String>> _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
  ];

  @override
  Widget build(BuildContext context) {
    // A phone keypad has 1 at the top left in every language, so the pad
    // stays left-to-right inside the Arabic app.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final row in _rows)
            _PadRow(
              children: [
                for (final digit in row)
                  _DigitKey(digit: digit, onDigit: isEnabled ? onDigit : null),
              ],
            ),
          _PadRow(
            children: [
              const SizedBox.square(dimension: ParentLockStyle.pinKeySize),
              _DigitKey(digit: '0', onDigit: isEnabled ? onDigit : null),
              _BackspaceKey(onPressed: isEnabled ? onBackspace : null),
            ],
          ),
        ],
      ),
    );
  }
}

class _PadRow extends StatelessWidget {
  const _PadRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: ParentLockStyle.pinKeyGap / 2,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final child in children)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ParentLockStyle.pinKeyGap / 2,
              ),
              child: child,
            ),
        ],
      ),
    );
  }
}

class _DigitKey extends StatelessWidget {
  const _DigitKey({required this.digit, required this.onDigit});

  final String digit;
  final ValueChanged<String>? onDigit;

  @override
  Widget build(BuildContext context) {
    final onDigit = this.onDigit;
    return SizedBox.square(
      dimension: ParentLockStyle.pinKeySize,
      child: FilledButton.tonal(
        style: FilledButton.styleFrom(
          shape: const CircleBorder(),
          padding: EdgeInsets.zero,
        ),
        onPressed: onDigit == null ? null : () => onDigit(digit),
        child: Text(digit, style: Theme.of(context).textTheme.headlineSmall),
      ),
    );
  }
}

class _BackspaceKey extends StatelessWidget {
  const _BackspaceKey({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: ParentLockStyle.pinKeySize,
      child: IconButton(
        tooltip: ParentLockTexts.deleteDigit,
        onPressed: onPressed,
        icon: const Icon(Icons.backspace_outlined),
      ),
    );
  }
}
