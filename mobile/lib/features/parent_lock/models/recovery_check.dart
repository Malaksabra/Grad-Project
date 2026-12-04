/// The answer when the parents sign in to reset a forgotten PIN.
enum RecoveryCheck {
  /// The account is the linked one, so a new PIN can be made.
  matches,

  /// The parents signed in with another account.
  differentAccount,

  /// No account is linked, so the PIN cannot be reset this way.
  noLinkedAccount,
}
