import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';

import '../parent_lock_texts.dart';
import 'biometric_authenticator.dart';

/// Uses the phone's fingerprint or face through the local_auth package.
class LocalAuthBiometricAuthenticator implements BiometricAuthenticator {
  LocalAuthBiometricAuthenticator([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isAvailable() async {
    try {
      if (!await _auth.isDeviceSupported()) return false;
      if (!await _auth.canCheckBiometrics) return false;
      final registered = await _auth.getAvailableBiometrics();
      return registered.isNotEmpty;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      // For example on the web, where there is no fingerprint or face.
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        authMessages: const [
          AndroidAuthMessages(
            signInTitle: ParentLockTexts.biometricDialogTitle,
            biometricHint: ParentLockTexts.biometricDialogHint,
            cancelButton: ParentLockTexts.usePinInstead,
          ),
          IOSAuthMessages(cancelButton: ParentLockTexts.usePinInstead),
        ],
        // biometricOnly: the phone's PIN or pattern must never open the
        // parents' area, because the child may know it.
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } on PlatformException {
      // Too many tries, no fingerprint registered, and similar cases. The
      // parents can still use the app's PIN.
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
