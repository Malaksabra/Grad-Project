import 'package:flutter/material.dart';

import 'parent_lock_texts.dart';
import 'screens/parent_unlock_screen.dart';

/// Asks for the fingerprint, face or PIN, and returns true when it matched.
///
/// It asks every time it is called. There is no "still unlocked" period, so
/// call it each time someone opens the parents' area:
///
/// ```dart
/// if (await requireParentUnlock(context)) {
///   // open the parents' area
/// }
/// ```
Future<bool> requireParentUnlock(
  BuildContext context, {
  String title = ParentLockTexts.unlockTitle,
  String biometricReason = ParentLockTexts.biometricReason,
}) async {
  final isUnlocked = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) =>
          ParentUnlockScreen(title: title, biometricReason: biometricReason),
    ),
  );
  return isUnlocked ?? false;
}
