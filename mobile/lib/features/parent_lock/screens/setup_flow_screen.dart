import 'package:flutter/material.dart';

import '../models/linked_account.dart';
import '../parent_lock_scope.dart';
import '../parent_lock_style.dart';
import '../parent_lock_texts.dart';
import '../widgets/account_offer_view.dart';
import '../widgets/lock_header.dart';
import '../widgets/pin_creation_view.dart';

enum _SetupStep { createPin, account, noRecoveryWarning }

/// The first setup: a PIN (required), then the optional account, then a
/// warning when the PIN is the only way in and there is no account.
class SetupFlowScreen extends StatefulWidget {
  const SetupFlowScreen({super.key});

  @override
  State<SetupFlowScreen> createState() => _SetupFlowScreenState();
}

class _SetupFlowScreenState extends State<SetupFlowScreen> {
  _SetupStep _step = _SetupStep.createPin;
  bool _hasBiometrics = false;

  Future<void> _onPinCreated(String pin) async {
    final controller = ParentLockScope.servicesOf(context).controller;
    await controller.setPin(pin);
    final hasBiometrics = await controller.isBiometricsAvailable();
    if (!mounted) return;
    setState(() {
      _hasBiometrics = hasBiometrics;
      _step = _SetupStep.account;
    });
  }

  Future<void> _onSignedIn(LinkedAccount account) async {
    final controller = ParentLockScope.servicesOf(context).controller;
    await controller.linkAccount(account);
    await controller.completeSetup();
  }

  void _onNotNow() {
    if (_hasBiometrics) {
      _finish();
    } else {
      setState(() => _step = _SetupStep.noRecoveryWarning);
    }
  }

  // The gate above shows the app as soon as setup is complete.
  Future<void> _finish() =>
      ParentLockScope.servicesOf(context).controller.completeSetup();

  @override
  Widget build(BuildContext context) {
    // Setup cannot be skipped, so the back button does nothing here.
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(ParentLockTexts.setupTitle),
          centerTitle: true,
          automaticallyImplyLeading: false,
        ),
        body: LockPageBody(
          child: switch (_step) {
            _SetupStep.createPin => PinCreationView(onCreated: _onPinCreated),
            _SetupStep.account => AccountOfferView(
              note: _hasBiometrics ? ParentLockTexts.biometricsNote : null,
              onSignedIn: _onSignedIn,
              onNotNow: _onNotNow,
            ),
            _SetupStep.noRecoveryWarning => _NoRecoveryWarning(
              onUnderstood: _finish,
              onLinkAccount: () => setState(() => _step = _SetupStep.account),
            ),
          },
        ),
      ),
    );
  }
}

class _NoRecoveryWarning extends StatelessWidget {
  const _NoRecoveryWarning({
    required this.onUnderstood,
    required this.onLinkAccount,
  });

  final VoidCallback onUnderstood;
  final VoidCallback onLinkAccount;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LockHeader(
          icon: Icons.warning_amber_rounded,
          title: ParentLockTexts.noRecoveryTitle,
          body: ParentLockTexts.noRecoveryBody,
        ),
        const SizedBox(height: ParentLockStyle.gap * 2),
        FilledButton(
          onPressed: onUnderstood,
          child: const Text(ParentLockTexts.understood),
        ),
        const SizedBox(height: ParentLockStyle.smallGap),
        TextButton(
          onPressed: onLinkAccount,
          child: const Text(ParentLockTexts.linkAccountInstead),
        ),
      ],
    );
  }
}
