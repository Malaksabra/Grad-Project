import 'package:flutter/material.dart';

import '../logic/parent_lock_controller.dart';
import '../models/recovery_check.dart';
import '../parent_lock_scope.dart';
import '../parent_lock_style.dart';
import '../parent_lock_texts.dart';
import '../widgets/lock_header.dart';
import '../widgets/pin_creation_view.dart';

/// Confirms who the parents are with the fingerprint or face (when on) or
/// the linked Google account, then makes a new PIN. Closes with true when
/// the new PIN is saved.
class ForgotPinScreen extends StatefulWidget {
  const ForgotPinScreen({super.key, required this.canUseBiometrics});

  /// True when the fingerprint or face is on and the phone has one.
  final bool canUseBiometrics;

  @override
  State<ForgotPinScreen> createState() => _ForgotPinScreenState();
}

class _ForgotPinScreenState extends State<ForgotPinScreen> {
  late final ParentLockController _controller;
  bool _isVerified = false;
  bool _isBusy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = ParentLockScope.servicesOf(context).controller;
  }

  @override
  void dispose() {
    // Leaving without a new PIN must not leave a new PIN allowed.
    _controller.cancelNewPin();
    super.dispose();
  }

  String get _body {
    final hasAccount = _controller.hasLinkedAccount;
    if (widget.canUseBiometrics && hasAccount) {
      return ParentLockTexts.recoveryBodyBoth;
    }
    return widget.canUseBiometrics
        ? ParentLockTexts.recoveryBodyBiometrics
        : ParentLockTexts.recoveryBody;
  }

  Future<void> _confirmWithBiometrics() async {
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      final isMatch = await _controller.verifyRecoveryWithBiometrics(
        ParentLockTexts.recoveryBiometricReason,
      );
      if (mounted && isMatch) setState(() => _isVerified = true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _signIn() async {
    final accounts = ParentLockScope.servicesOf(context).accountService;
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      final account = await accounts.signIn();
      if (account == null) return;
      final result = await _controller.verifyRecoveryAccount(account);
      // Only the account id is needed, so the session is not kept.
      await accounts.signOut();
      if (!mounted) return;
      setState(() {
        _isVerified = result == RecoveryCheck.matches;
        _error = switch (result) {
          RecoveryCheck.matches => null,
          RecoveryCheck.differentAccount => ParentLockTexts.differentAccount,
          RecoveryCheck.noLinkedAccount => ParentLockTexts.noRecoveryBody,
        };
      });
    } on Object catch (error) {
      debugPrint('Recovery sign-in failed: $error');
      if (mounted) setState(() => _error = ParentLockTexts.signInError);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _onNewPin(String pin) async {
    await _controller.setPin(pin);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(ParentLockTexts.recoveryTitle),
        centerTitle: true,
      ),
      body: LockPageBody(
        child: _isVerified
            ? PinCreationView(
                title: ParentLockTexts.newPinTitle,
                hint: ParentLockTexts.newPinHint,
                onCreated: _onNewPin,
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LockHeader(
                    icon: Icons.key_rounded,
                    title: ParentLockTexts.recoveryTitle,
                    body: _body,
                  ),
                  ErrorLine(message: _error),
                  const SizedBox(height: ParentLockStyle.gap * 2),
                  if (widget.canUseBiometrics) ...[
                    FilledButton.icon(
                      onPressed: _isBusy ? null : _confirmWithBiometrics,
                      icon: const Icon(Icons.fingerprint_rounded),
                      label: const Text(ParentLockTexts.confirmWithBiometrics),
                    ),
                    const SizedBox(height: ParentLockStyle.smallGap),
                  ],
                  if (_controller.hasLinkedAccount)
                    FilledButton.tonalIcon(
                      onPressed: _isBusy ? null : _signIn,
                      icon: const Icon(Icons.login_rounded),
                      label: const Text(ParentLockTexts.signInWithGoogle),
                    ),
                ],
              ),
      ),
    );
  }
}
