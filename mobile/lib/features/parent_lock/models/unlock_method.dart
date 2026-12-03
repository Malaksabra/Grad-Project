/// How the parents open the parents' area.
enum UnlockMethod {
  /// Fingerprint or face first, with the PIN when it fails or is not
  /// available. This is the default.
  biometricsThenPin,

  /// Only the PIN, even when the phone has a fingerprint or face.
  pinOnly,
}
