/// What happened when a PIN was entered.
sealed class PinCheckResult {
  const PinCheckResult();
}

/// The PIN was right.
class PinAccepted extends PinCheckResult {
  const PinAccepted();
}

/// The PIN was wrong, and the parents can still try [attemptsLeft] times
/// before PIN entry is locked.
class PinRejected extends PinCheckResult {
  const PinRejected(this.attemptsLeft);

  final int attemptsLeft;
}

/// PIN entry is locked for [remaining]. The PIN was not checked.
class PinLocked extends PinCheckResult {
  const PinLocked(this.remaining);

  final Duration remaining;
}
