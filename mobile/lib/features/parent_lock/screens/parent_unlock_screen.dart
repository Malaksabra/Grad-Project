import 'dart:async';

import 'package:flutter/material.dart';

import '../logic/parent_lock_controller.dart';
import '../models/pin_check_result.dart';
import '../parent_lock_scope.dart';
import '../parent_lock_style.dart';
import '../parent_lock_texts.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/lock_header.dart';
import '../widgets/pin_entry.dart';
import 'forgot_pin_screen.dart';

/// Asks for the fingerprint or face first (when on), then the PIN.
/// Closes with true when it matched, and false when the parents go back.
///
/// Open it with requireParentUnlock, not directly.
class ParentUnlockScreen extends StatefulWidget {
  const ParentUnlockScreen({
    super.key,
    required this.title,
    required this.biometricReason,
  });

  final String title;

  /// Shown by the phone in its fingerprint or face dialog.
  final String biometricReason;

  @override
  State<ParentUnlockScreen> createState() => _ParentUnlockScreenState();
}

class _ParentUnlockScreenState extends State<ParentUnlockScreen> {
  late final ParentLockController _controller;
  bool _canUseBiometrics = false;
  String? _message;
  Timer? _lockTimer;

  @override
  void initState() {
    super.initState();
    _controller = ParentLockScope.servicesOf(context).controller;
    _updateLock();
    _start();
  }

  @override
  void dispose() {
    _lockTimer?.cancel();
    super.dispose();
  }

  bool get _isPinLocked => _controller.lockRemaining() != null;

  Future<void> _start() async {
    final canUseBiometrics = await _controller.shouldOfferBiometrics();
    if (!mounted) return;
    setState(() => _canUseBiometrics = canUseBiometrics);
    // The fingerprint or face is the default, so ask for it right away.
    if (canUseBiometrics) await _tryBiometrics();
  }

  Future<void> _tryBiometrics() async {
    final isMatch = await _controller.unlockWithBiometrics(
      widget.biometricReason,
    );
    if (isMatch && mounted) Navigator.of(context).pop(true);
  }

  Future<void> _onPin(String pin) async {
    final result = await _controller.checkPin(pin);
    if (!mounted) return;
    switch (result) {
      case PinAccepted():
        Navigator.of(context).pop(true);
      case PinRejected(:final attemptsLeft):
        setState(() => _message = ParentLockTexts.wrongPin(attemptsLeft));
      case PinLocked():
        setState(_updateLock);
    }
  }

  // Shows the seconds left while PIN entry is locked, and clears the
  // message when the minute is over. Callers rebuild the page.
  void _updateLock() {
    final remaining = _controller.lockRemaining();
    if (remaining == null) {
      _lockTimer?.cancel();
      _lockTimer = null;
      return;
    }
    _message = ParentLockTexts.lockedFor(remaining);
    _lockTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_isPinLocked) {
          _message = ParentLockTexts.lockedFor(_controller.lockRemaining()!);
        } else {
          _message = null;
          _lockTimer?.cancel();
          _lockTimer = null;
        }
      });
    });
  }

  Future<void> _forgotPin() async {
    if (!_controller.hasLinkedAccount) {
      await showInfoDialog(
        context,
        title: ParentLockTexts.recoveryTitle,
        body: ParentLockTexts.noRecoveryBody,
      );
      return;
    }
    final hasNewPin = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const ForgotPinScreen()));
    if ((hasNewPin ?? false) && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
        leading: CloseButton(onPressed: () => Navigator.of(context).pop(false)),
      ),
      body: LockPageBody(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LockHeader(
              icon: Icons.lock_outline_rounded,
              title: ParentLockTexts.unlockHint,
            ),
            ErrorLine(message: _message),
            const SizedBox(height: ParentLockStyle.gap * 2),
            PinEntry(onCompleted: _onPin, isEnabled: !_isPinLocked),
            const SizedBox(height: ParentLockStyle.gap),
            if (_canUseBiometrics)
              TextButton.icon(
                onPressed: _tryBiometrics,
                icon: const Icon(Icons.fingerprint_rounded),
                label: const Text(ParentLockTexts.useBiometrics),
              ),
            TextButton(
              onPressed: _forgotPin,
              child: const Text(ParentLockTexts.forgotPin),
            ),
          ],
        ),
      ),
    );
  }
}
