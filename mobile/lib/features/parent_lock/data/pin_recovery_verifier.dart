import '../models/linked_account.dart';
import '../models/recovery_check.dart';

/// Decides if the account the parents just signed in with may reset a
/// forgotten PIN.
///
/// Today the answer comes from the account id saved on the phone
/// ([LocalPinRecoveryVerifier]). When the backend is ready, a new class that
/// asks the server can replace it without changing the screens or the lock.
abstract interface class PinRecoveryVerifier {
  Future<RecoveryCheck> check(LinkedAccount signedInAccount);
}
