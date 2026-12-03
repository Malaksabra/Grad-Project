import '../models/linked_account.dart';
import '../models/recovery_check.dart';
import 'parent_lock_storage.dart';
import 'pin_recovery_verifier.dart';

/// Compares the signed-in account with the account id saved on the phone.
///
/// Temporary until the backend exists. See [PinRecoveryVerifier].
class LocalPinRecoveryVerifier implements PinRecoveryVerifier {
  LocalPinRecoveryVerifier(this._storage);

  final ParentLockStorage _storage;

  @override
  Future<RecoveryCheck> check(LinkedAccount signedInAccount) async {
    final linked = await _storage.readLinkedAccount();
    if (linked == null) return RecoveryCheck.noLinkedAccount;
    return linked.id == signedInAccount.id
        ? RecoveryCheck.matches
        : RecoveryCheck.differentAccount;
  }
}
