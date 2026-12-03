import 'package:flutter/material.dart';

import '../models/recovery_check.dart';
import '../parent_lock_scope.dart';
import '../parent_lock_style.dart';
import '../parent_lock_texts.dart';
import '../widgets/lock_header.dart';
import '../widgets/pin_creation_view.dart';

/// Signs in with the linked Google account, then makes a new PIN.
/// Closes with true when the new PIN is saved.
class ForgotPinScreen extends StatefulWidget {
  const ForgotPinScreen({super.key});

  @override
  State<ForgotPinScreen> createState() => _ForgotPinScreenState();
}

class _ForgotPinScreenState extends State<ForgotPinScreen> {
  bool _isVerified = false;
  bool _isSigningIn = false;
  String? _error;

  Future<void> _signIn() async {
    final services = ParentLockScope.servicesOf(context);
    setState(() {
      _isSigningIn = true;
      _error = null;
    });
    try {
      final account = await services.accountService.signIn();
      if (account == null) return;
      final result = await services.controller.verifyRecoveryAccount(account);
      // Only the account id is needed, so the session is not kept.
      await services.accountService.signOut();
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
      if (mounted) setState(() => _isSigningIn = false);
    }
  }

  Future<void> _onNewPin(String pin) async {
    await ParentLockScope.servicesOf(context).controller.setPin(pin);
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
                onCreated: _onNewPin,
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const LockHeader(
                    icon: Icons.key_rounded,
                    title: ParentLockTexts.recoveryTitle,
                    body: ParentLockTexts.recoveryBody,
                  ),
                  ErrorLine(message: _error),
                  const SizedBox(height: ParentLockStyle.gap * 2),
                  FilledButton.icon(
                    onPressed: _isSigningIn ? null : _signIn,
                    icon: const Icon(Icons.login_rounded),
                    label: const Text(ParentLockTexts.signInWithGoogle),
                  ),
                ],
              ),
      ),
    );
  }
}
