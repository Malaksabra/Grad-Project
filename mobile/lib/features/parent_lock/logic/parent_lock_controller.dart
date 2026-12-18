import 'package:flutter/foundation.dart';

import '../data/app_data_wiper.dart';
import '../data/biometric_authenticator.dart';
import '../data/parent_lock_storage.dart';
import '../data/pin_recovery_verifier.dart';
import '../models/linked_account.dart';
import '../models/pin_check_result.dart';
import '../models/recovery_check.dart';
import '../models/unlock_method.dart';
import 'pin_hasher.dart';

/// The rules of the parents' lock, with no UI.
///
/// It knows if setup is done, checks the PIN, counts wrong tries, locks PIN
/// entry for a minute after too many, decides when to use the fingerprint or
/// face, and handles a forgotten PIN.
class ParentLockController extends ChangeNotifier {
  ParentLockController({
    required ParentLockStorage storage,
    required BiometricAuthenticator biometrics,
    required PinRecoveryVerifier recoveryVerifier,
    PinHasher hasher = const PinHasher(),
    DateTime Function() now = DateTime.now,
  }) : _storage = storage,
       _biometrics = biometrics,
       _recoveryVerifier = recoveryVerifier,
       _hasher = hasher,
       _now = now;

  static const int pinLength = 4;
  static const int maxFailedAttempts = 5;
  static const Duration lockDuration = Duration(minutes: 1);

  static final RegExp _pinPattern = RegExp('^[0-9]{$pinLength}\$');

  final ParentLockStorage _storage;
  final BiometricAuthenticator _biometrics;
  final PinRecoveryVerifier _recoveryVerifier;
  final PinHasher _hasher;
  final DateTime Function() _now;

  bool _isLoaded = false;
  bool _hasLoadError = false;
  bool _isSetupComplete = false;
  String? _pinRecord;
  UnlockMethod _unlockMethod = UnlockMethod.biometricsThenPin;
  LinkedAccount? _linkedAccount;
  int _failedAttempts = 0;
  DateTime? _lockedUntil;
  // True for one new PIN, after the parents proved who they are to change
  // a PIN or replace a forgotten one.
  bool _isNewPinAllowed = false;

  bool get isLoaded => _isLoaded;
  bool get hasLoadError => _hasLoadError;
  bool get isSetupComplete => _isSetupComplete;
  bool get hasPin => _pinRecord != null;
  UnlockMethod get unlockMethod => _unlockMethod;
  LinkedAccount? get linkedAccount => _linkedAccount;
  bool get hasLinkedAccount => _linkedAccount != null;
  int get failedAttempts => _failedAttempts;

  /// A new PIN can be set during setup, or once after the parents proved who
  /// they are: with the current PIN, fingerprint or face to change it, or
  /// with the fingerprint, face or linked account when it was forgotten.
  bool get canSetPin => !_isSetupComplete || _isNewPinAllowed;

  static bool isValidPin(String pin) => _pinPattern.hasMatch(pin);

  /// Reads the saved state. Safe to call more than once.
  Future<void> load() async {
    try {
      _isSetupComplete = await _storage.readIsSetupComplete();
      _pinRecord = await _storage.readPinRecord();
      _unlockMethod = await _storage.readUnlockMethod();
      _linkedAccount = await _storage.readLinkedAccount();
      _failedAttempts = await _storage.readFailedAttempts();
      _lockedUntil = await _storage.readLockedUntil();
      // A finished setup always has a PIN. If it is missing, the saved data
      // is broken, so setup starts again instead of locking the parents out.
      if (_pinRecord == null) _isSetupComplete = false;
      _hasLoadError = false;
    } on Object catch (error) {
      debugPrint('Parent lock failed to load: $error');
      _hasLoadError = true;
    }
    _isLoaded = true;
    notifyListeners();
  }

  /// Saves a new PIN, during setup, or after [allowPinChange],
  /// [verifyRecoveryWithBiometrics] or [verifyRecoveryAccount].
  Future<void> setPin(String pin) async {
    if (!isValidPin(pin)) {
      throw ArgumentError.value(pin, 'pin', 'must be $pinLength digits');
    }
    if (!canSetPin) {
      throw StateError('A new PIN needs setup or a confirmed recovery.');
    }
    final record = _hasher.hash(pin);
    await _storage.writePinRecord(record);
    _pinRecord = record;
    _isNewPinAllowed = false;
    await _clearFailedAttempts();
    notifyListeners();
  }

  /// Ends setup. Only possible once a PIN exists.
  Future<void> completeSetup() async {
    if (!hasPin) throw StateError('Setup needs a PIN first.');
    await _storage.writeIsSetupComplete(true);
    _isSetupComplete = true;
    notifyListeners();
  }

  /// How long PIN entry stays locked, or null when it is open.
  Duration? lockRemaining() {
    final lockedUntil = _lockedUntil;
    if (lockedUntil == null) return null;
    final remaining = lockedUntil.difference(_now());
    if (remaining <= Duration.zero) return null;
    // If the phone's clock was moved back, the lock must still end after at
    // most one minute.
    return remaining > lockDuration ? lockDuration : remaining;
  }

  /// Checks [pin]. After [maxFailedAttempts] wrong tries, PIN entry is
  /// locked for [lockDuration]. The count is saved, so closing the app does
  /// not reset it.
  Future<PinCheckResult> checkPin(String pin) async {
    final remaining = lockRemaining();
    if (remaining != null) return PinLocked(remaining);

    final record = _pinRecord;
    if (record != null && _hasher.verify(pin, record)) {
      await _clearFailedAttempts();
      notifyListeners();
      return const PinAccepted();
    }

    _failedAttempts++;
    if (_failedAttempts >= maxFailedAttempts) {
      _failedAttempts = 0;
      _lockedUntil = _now().add(lockDuration);
      await _storage.writeFailedAttempts(_failedAttempts);
      await _storage.writeLockedUntil(_lockedUntil);
      notifyListeners();
      return const PinLocked(lockDuration);
    }
    await _storage.writeFailedAttempts(_failedAttempts);
    notifyListeners();
    return PinRejected(maxFailedAttempts - _failedAttempts);
  }

  /// True when the phone has a fingerprint or face registered.
  Future<bool> isBiometricsAvailable() => _biometrics.isAvailable();

  /// True when the fingerprint or face should be offered: the parents did
  /// not choose "PIN only", and the phone has one registered.
  Future<bool> shouldOfferBiometrics() async =>
      _unlockMethod == UnlockMethod.biometricsThenPin &&
      await _biometrics.isAvailable();

  /// Asks for the fingerprint or face. False means: use the PIN.
  Future<bool> unlockWithBiometrics(String reason) async {
    if (!await shouldOfferBiometrics()) return false;
    final isMatch = await _biometrics.authenticate(reason);
    if (isMatch) {
      // The parent proved who they are, so earlier wrong PINs are forgiven.
      await _clearFailedAttempts();
      notifyListeners();
    }
    return isMatch;
  }

  Future<void> setUnlockMethod(UnlockMethod method) async {
    await _storage.writeUnlockMethod(method);
    _unlockMethod = method;
    notifyListeners();
  }

  Future<void> linkAccount(LinkedAccount account) async {
    await _storage.writeLinkedAccount(account);
    _linkedAccount = account;
    notifyListeners();
  }

  Future<void> unlinkAccount() async {
    await _storage.writeLinkedAccount(null);
    _linkedAccount = null;
    notifyListeners();
  }

  /// Checks the account the parents signed in with after forgetting the
  /// PIN. When it is the linked account, [setPin] is allowed once.
  Future<RecoveryCheck> verifyRecoveryAccount(LinkedAccount account) async {
    final result = await _recoveryVerifier.check(account);
    if (result == RecoveryCheck.matches) {
      _isNewPinAllowed = true;
      await _clearFailedAttempts();
      notifyListeners();
    }
    return result;
  }

  /// Confirms a forgotten PIN with the fingerprint or face, when it is on.
  /// When it matches, [setPin] is allowed once.
  Future<bool> verifyRecoveryWithBiometrics(String reason) async {
    if (!await unlockWithBiometrics(reason)) return false;
    _isNewPinAllowed = true;
    return true;
  }

  /// Lets the parents change the PIN once [confirmIdentity] succeeds (the
  /// current PIN, fingerprint or face). Returns true when [setPin] is
  /// allowed.
  Future<bool> allowPinChange({
    required Future<bool> Function() confirmIdentity,
  }) async {
    if (!await confirmIdentity()) return false;
    _isNewPinAllowed = true;
    return true;
  }

  /// Takes back the permission for a new PIN, when the parents leave
  /// without making one.
  void cancelNewPin() => _isNewPinAllowed = false;

  /// Deletes all the app's data, but only when [confirmIdentity] succeeds
  /// (fingerprint, face or PIN), even if the parents' area is already open.
  /// Returns true when the data was deleted.
  Future<bool> wipeAllData({
    required Future<bool> Function() confirmIdentity,
    required AppDataWiper wiper,
  }) async {
    if (!await confirmIdentity()) return false;
    await wiper.wipeAll();
    _isSetupComplete = false;
    _pinRecord = null;
    _unlockMethod = UnlockMethod.biometricsThenPin;
    _linkedAccount = null;
    _failedAttempts = 0;
    _lockedUntil = null;
    _isNewPinAllowed = false;
    notifyListeners();
    return true;
  }

  Future<void> _clearFailedAttempts() async {
    if (_failedAttempts == 0 && _lockedUntil == null) return;
    _failedAttempts = 0;
    _lockedUntil = null;
    await _storage.writeFailedAttempts(0);
    await _storage.writeLockedUntil(null);
  }
}
