import '../models/linked_account.dart';
import '../models/unlock_method.dart';
import 'key_value_store.dart';

/// Reads and writes everything the parents' lock keeps.
///
/// Everything goes to secure storage, the attempts counter too, so it is
/// harder to reset it by editing the app's files.
class ParentLockStorage {
  ParentLockStorage(this._store);

  final KeyValueStore _store;

  static const String _pinRecordKey = 'parent_lock_pin_record';
  static const String _setupCompleteKey = 'parent_lock_setup_complete';
  static const String _unlockMethodKey = 'parent_lock_unlock_method';
  static const String _failedAttemptsKey = 'parent_lock_failed_attempts';
  static const String _lockedUntilKey = 'parent_lock_locked_until';
  static const String _accountIdKey = 'parent_lock_account_id';
  static const String _accountEmailKey = 'parent_lock_account_email';

  Future<String?> readPinRecord() => _store.read(_pinRecordKey);

  Future<void> writePinRecord(String record) =>
      _store.write(_pinRecordKey, record);

  Future<bool> readIsSetupComplete() async =>
      await _store.read(_setupCompleteKey) == 'true';

  Future<void> writeIsSetupComplete(bool isComplete) =>
      _store.write(_setupCompleteKey, '$isComplete');

  Future<UnlockMethod> readUnlockMethod() async {
    final name = await _store.read(_unlockMethodKey);
    return UnlockMethod.values.firstWhere(
      (method) => method.name == name,
      orElse: () => UnlockMethod.biometricsThenPin,
    );
  }

  Future<void> writeUnlockMethod(UnlockMethod method) =>
      _store.write(_unlockMethodKey, method.name);

  Future<int> readFailedAttempts() async =>
      int.tryParse(await _store.read(_failedAttemptsKey) ?? '') ?? 0;

  Future<void> writeFailedAttempts(int attempts) =>
      _store.write(_failedAttemptsKey, '$attempts');

  Future<DateTime?> readLockedUntil() async {
    final value = int.tryParse(await _store.read(_lockedUntilKey) ?? '');
    return value == null ? null : DateTime.fromMillisecondsSinceEpoch(value);
  }

  Future<void> writeLockedUntil(DateTime? time) => time == null
      ? _store.delete(_lockedUntilKey)
      : _store.write(_lockedUntilKey, '${time.millisecondsSinceEpoch}');

  Future<LinkedAccount?> readLinkedAccount() async {
    final id = await _store.read(_accountIdKey);
    if (id == null) return null;
    final email = await _store.read(_accountEmailKey) ?? '';
    return LinkedAccount(id: id, email: email);
  }

  Future<void> writeLinkedAccount(LinkedAccount? account) async {
    if (account == null) {
      await _store.delete(_accountIdKey);
      await _store.delete(_accountEmailKey);
    } else {
      await _store.write(_accountIdKey, account.id);
      await _store.write(_accountEmailKey, account.email);
    }
  }
}
