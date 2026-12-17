import 'package:flutter/material.dart';

import '../models/linked_account.dart';
import '../parent_lock_scope.dart';
import '../parent_lock_style.dart';
import '../parent_lock_texts.dart';
import 'lock_header.dart';

/// Offers the optional Google account, with a "not now" button.
///
/// Used at the end of setup and from the parents' settings.
class AccountOfferView extends StatefulWidget {
  const AccountOfferView({
    super.key,
    required this.onSignedIn,
    required this.onNotNow,
    this.note,
  });

  final Future<void> Function(LinkedAccount account) onSignedIn;
  final VoidCallback onNotNow;

  /// An extra line under the explanation, for example about the fingerprint.
  final String? note;

  @override
  State<AccountOfferView> createState() => _AccountOfferViewState();
}

class _AccountOfferViewState extends State<AccountOfferView> {
  bool _isSigningIn = false;
  String? _error;

  Future<void> _signIn() async {
    final accounts = ParentLockScope.servicesOf(context).accountService;
    setState(() {
      _isSigningIn = true;
      _error = null;
    });
    try {
      final account = await accounts.signIn();
      if (account != null) await widget.onSignedIn(account);
    } on Object catch (error) {
      debugPrint('Google sign-in failed: $error');
      if (mounted) setState(() => _error = ParentLockTexts.signInError);
    } finally {
      if (mounted) setState(() => _isSigningIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final note = widget.note;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LockHeader(
          icon: Icons.account_circle_outlined,
          title: ParentLockTexts.accountTitle,
          body: ParentLockTexts.accountBody,
        ),
        if (note != null) ...[
          const SizedBox(height: ParentLockStyle.gap),
          Text(
            note,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
        ErrorLine(message: _error),
        const SizedBox(height: ParentLockStyle.gap * 2),
        FilledButton.icon(
          onPressed: _isSigningIn ? null : _signIn,
          icon: _isSigningIn
              ? const SizedBox.square(
                  dimension: ParentLockStyle.gap,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.login_rounded),
          label: const Text(ParentLockTexts.signInWithGoogle),
        ),
        const SizedBox(height: ParentLockStyle.smallGap),
        TextButton(
          onPressed: _isSigningIn ? null : widget.onNotNow,
          child: const Text(ParentLockTexts.notNow),
        ),
      ],
    );
  }
}
