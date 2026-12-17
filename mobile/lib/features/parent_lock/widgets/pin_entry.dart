import 'package:flutter/material.dart';

import '../logic/parent_lock_controller.dart';
import '../parent_lock_style.dart';
import 'pin_dots.dart';
import 'pin_pad.dart';

/// The dots and the keys. Calls [onCompleted] when 4 digits are typed, then
/// clears the digits.
class PinEntry extends StatefulWidget {
  const PinEntry({super.key, required this.onCompleted, this.isEnabled = true});

  final Future<void> Function(String pin) onCompleted;
  final bool isEnabled;

  @override
  State<PinEntry> createState() => _PinEntryState();
}

class _PinEntryState extends State<PinEntry> {
  String _digits = '';
  bool _isChecking = false;

  bool get _acceptsInput => widget.isEnabled && !_isChecking;

  void _addDigit(String digit) {
    if (!_acceptsInput || _digits.length >= ParentLockController.pinLength) {
      return;
    }
    setState(() => _digits += digit);
    if (_digits.length == ParentLockController.pinLength) _submit();
  }

  void _removeDigit() {
    if (!_acceptsInput || _digits.isEmpty) return;
    setState(() => _digits = _digits.substring(0, _digits.length - 1));
  }

  Future<void> _submit() async {
    setState(() => _isChecking = true);
    try {
      await widget.onCompleted(_digits);
    } finally {
      // The parent widget may have replaced this one while checking.
      if (mounted) {
        setState(() {
          _digits = '';
          _isChecking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PinDots(filled: _digits.length, total: ParentLockController.pinLength),
        const SizedBox(height: ParentLockStyle.gap * 2),
        PinPad(
          onDigit: _addDigit,
          onBackspace: _removeDigit,
          isEnabled: _acceptsInput,
        ),
      ],
    );
  }
}
