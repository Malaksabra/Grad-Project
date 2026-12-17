import 'package:flutter/material.dart';

import '../parent_lock_style.dart';
import '../parent_lock_texts.dart';
import 'lock_header.dart';
import 'pin_entry.dart';

/// Asks for a new PIN twice, and calls [onCreated] when both match.
class PinCreationView extends StatefulWidget {
  const PinCreationView({
    super.key,
    required this.onCreated,
    this.title = ParentLockTexts.createPinTitle,
    this.hint = ParentLockTexts.createPinHint,
  });

  final Future<void> Function(String pin) onCreated;
  final String title;
  final String hint;

  @override
  State<PinCreationView> createState() => _PinCreationViewState();
}

class _PinCreationViewState extends State<PinCreationView> {
  String? _firstPin;
  String? _error;

  bool get _isConfirming => _firstPin != null;

  Future<void> _onPin(String pin) async {
    final firstPin = _firstPin;
    if (firstPin == null) {
      setState(() {
        _firstPin = pin;
        _error = null;
      });
      return;
    }
    if (pin != firstPin) {
      setState(() {
        _firstPin = null;
        _error = ParentLockTexts.pinsDoNotMatch;
      });
      return;
    }
    try {
      await widget.onCreated(pin);
    } on Object {
      if (!mounted) return;
      setState(() {
        _firstPin = null;
        _error = ParentLockTexts.pinSaveError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LockHeader(
          icon: Icons.lock_outline_rounded,
          title: _isConfirming ? ParentLockTexts.confirmPinTitle : widget.title,
          body: _isConfirming ? ParentLockTexts.confirmPinHint : widget.hint,
        ),
        ErrorLine(message: _error),
        const SizedBox(height: ParentLockStyle.gap),
        // A new key clears the dots between the first and second entry.
        PinEntry(key: ValueKey(_isConfirming), onCompleted: _onPin),
      ],
    );
  }
}
