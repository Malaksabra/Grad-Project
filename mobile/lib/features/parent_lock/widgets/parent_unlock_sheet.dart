import 'dart:async';

import 'package:flutter/material.dart';

import '../logic/parent_lock_controller.dart';
import '../models/pin_check_result.dart';
import '../parent_lock_scope.dart';
import '../parent_lock_style.dart';
import '../parent_lock_texts.dart';
import '../screens/forgot_pin_screen.dart';
import 'confirm_dialog.dart';
import 'lock_header.dart';
import 'pin_entry.dart';

/// Opens the PIN sheet from the bottom, over the page under it. Returns true
/// when the PIN (or the fingerprint or face, from its button) matched.
///
/// Use requireParentUnlock, which asks for the fingerprint or face first.
Future<bool> showParentUnlockSheet(
  BuildContext context, {
  required String title,
  required String biometricReason,
}) async {
  final isUnlocked = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) =>
        ParentUnlockSheet(title: title, biometricReason: biometricReason),
  );
  return isUnlocked ?? false;
}

/// The PIN pad in a sheet. Closes with true when it matched, and false when
/// the parents close it.
class ParentUnlockSheet extends StatefulWidget {
  const ParentUnlockSheet({
    super.key,
    required this.title,
    required this.biometricReason,
  });

  final String title;

  /// Shown by the phone in its fingerprint or face dialog.
  final String biometricReason;

  @override
  State<ParentUnlockSheet> createState() => _ParentUnlockSheetState();
}

class _ParentUnlockSheetState extends State<ParentUnlockSheet> {
  late final ParentLockController _controller;
  bool _canUseBiometrics = false;
  String? _message;
  Timer? _lockTimer;

  @override
  void initState() {
    super.initState();
    _controller = ParentLockScope.servicesOf(context).controller;
    _updateLock();
    _checkBiometrics();
  }

  @override
  void dispose() {
    _lockTimer?.cancel();
    super.dispose();
  }

  bool get _isPinLocked => _controller.lockRemaining() != null;

  Future<void> _checkBiometrics() async {
    final canUseBiometrics = await _controller.shouldOfferBiometrics();
    if (mounted) setState(() => _canUseBiometrics = canUseBiometrics);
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
  // message when the minute is over. Callers rebuild the sheet.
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
    // A new PIN needs the fingerprint or face, or the linked account.
    if (!_canUseBiometrics && !_controller.hasLinkedAccount) {
      await showInfoDialog(
        context,
        title: ParentLockTexts.recoveryTitle,
        body: ParentLockTexts.noRecoveryBody,
      );
      return;
    }
    final hasNewPin = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ForgotPinScreen(canUseBiometrics: _canUseBiometrics),
      ),
    );
    if ((hasNewPin ?? false) && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        ParentLockStyle.screenPadding,
        0,
        ParentLockStyle.screenPadding,
        ParentLockStyle.screenPadding,
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: ParentLockStyle.maxContentWidth,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: CloseButton(
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ),
              LockHeader(
                icon: Icons.lock_outline_rounded,
                title: widget.title,
                body: ParentLockTexts.unlockHint,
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
      ),
    );
  }
}
