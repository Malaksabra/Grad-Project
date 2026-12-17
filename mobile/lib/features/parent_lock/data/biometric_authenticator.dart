/// Checks the fingerprint or face of the person holding the phone.
abstract interface class BiometricAuthenticator {
  /// True when the phone can check a fingerprint or face, and one is
  /// registered on it.
  Future<bool> isAvailable();

  /// Asks for a fingerprint or face. True only when it matched. Never
  /// accepts the phone's own PIN, pattern or password.
  Future<bool> authenticate(String reason);
}
