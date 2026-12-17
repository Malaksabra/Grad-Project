import 'package:flutter/material.dart';

import 'parent_lock_scope.dart';
import 'parent_lock_texts.dart';
import 'screens/setup_flow_screen.dart';

/// Shows the setup until the parents made a PIN, and [child] after that.
///
/// It does not ask for the PIN when the app opens. Opening the parents' area
/// asks for it, through requireParentUnlock.
class ParentLockGate extends StatelessWidget {
  const ParentLockGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final controller = ParentLockScope.controllerOf(context);
    if (!controller.isLoaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (controller.hasLoadError) return const _LoadErrorView();
    if (!controller.isSetupComplete) return const SetupFlowScreen();
    return child;
  }
}

class _LoadErrorView extends StatelessWidget {
  const _LoadErrorView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              ParentLockTexts.loadError,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => ParentLockScope.servicesOf(context).start(),
              child: const Text(ParentLockTexts.tryAgain),
            ),
          ],
        ),
      ),
    );
  }
}
