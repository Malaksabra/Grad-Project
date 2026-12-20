import 'package:flutter/material.dart';

import '../parent_lock_style.dart';
import '../parent_lock_texts.dart';
import '../require_parent_unlock.dart';
import '../widgets/lock_header.dart';

/// Covers the parents' area after the phone was in someone else's hands, for
/// example after the specialist's evaluation form (requirement 12.2).
///
/// It asks for the lock as soon as it shows, and closes only when the lock
/// matched. If the lock is dismissed the parents' area stays covered: the
/// only other way out is back to the child's page.
class ParentRelockScreen extends StatefulWidget {
  const ParentRelockScreen({super.key});

  @override
  State<ParentRelockScreen> createState() => _ParentRelockScreenState();
}

class _ParentRelockScreenState extends State<ParentRelockScreen> {
  bool _isAsking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  Future<void> _unlock() async {
    if (_isAsking || !mounted) return;
    _isAsking = true;
    final isUnlocked = await requireParentUnlock(context);
    _isAsking = false;
    if (isUnlocked && mounted) Navigator.of(context).pop();
  }

  // The child's page is the first page of the app.
  void _goToChild() => Navigator.of(context).popUntil((route) => route.isFirst);

  @override
  Widget build(BuildContext context) {
    // The phone's back button must not show the parents' area either.
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: LockPageBody(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const LockHeader(
                icon: Icons.lock_outline_rounded,
                title: ParentLockTexts.relockTitle,
                body: ParentLockTexts.relockBody,
              ),
              const SizedBox(height: ParentLockStyle.gap * 2),
              FilledButton(
                onPressed: _unlock,
                child: const Text(ParentLockTexts.relockOpen),
              ),
              const SizedBox(height: ParentLockStyle.smallGap),
              TextButton(
                onPressed: _goToChild,
                child: const Text(ParentLockTexts.relockToChild),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
