import 'package:flutter/material.dart';

import 'parent_lock_scope.dart';
import 'parent_lock_texts.dart';
import 'widgets/parent_unlock_sheet.dart';

/// Asks for the fingerprint, face or PIN, and returns true when it matched.
///
/// When the fingerprint or face is on, the phone's own dialog shows right
/// over the current page. If it fails or the parents choose the PIN, the PIN
/// sheet slides up from the bottom.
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
  final controller = ParentLockScope.servicesOf(context).controller;
  if (await controller.unlockWithBiometrics(biometricReason)) return true;
  if (!context.mounted) return false;
  return showParentUnlockSheet(
    context,
    title: title,
    biometricReason: biometricReason,
  );
}
