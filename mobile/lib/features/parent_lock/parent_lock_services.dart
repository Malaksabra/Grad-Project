import 'data/account_service.dart';
import 'data/app_data_wiper.dart';
import 'data/fresh_install_guard.dart';
import 'data/google_account_service.dart';
import 'data/local_auth_biometric_authenticator.dart';
import 'data/local_pin_recovery_verifier.dart';
import 'data/parent_lock_storage.dart';
import 'data/secure_key_value_store.dart';
import 'logic/parent_lock_controller.dart';

/// Everything the parents' lock needs, built in one place.
///
/// The screens get these through [ParentLockScope], so tests can pass fakes
/// instead of the phone's storage, fingerprint and Google.
class ParentLockServices {
  ParentLockServices({
    required this.controller,
    required this.accountService,
    required this.dataWiper,
    required this.freshInstallGuard,
  });

  /// The real services, using the phone.
  factory ParentLockServices.device() {
    final secureStore = SecureKeyValueStore();
    final storage = ParentLockStorage(secureStore);
    return ParentLockServices(
      controller: ParentLockController(
        storage: storage,
        biometrics: LocalAuthBiometricAuthenticator(),
        // Swap for a backend check when the server is ready.
        recoveryVerifier: LocalPinRecoveryVerifier(storage),
      ),
      accountService: GoogleAccountService(),
      dataWiper: DeviceAppDataWiper(secureStore),
      freshInstallGuard: FreshInstallGuard(secureStore),
    );
  }

  final ParentLockController controller;
  final AccountService accountService;
  final AppDataWiper dataWiper;
  final FreshInstallGuard freshInstallGuard;

  /// Clears a PIN left from an old install, then reads the saved state.
  Future<void> start() async {
    try {
      await freshInstallGuard.run();
    } on Object {
      // If this fails, loading still decides what to show.
    }
    await controller.load();
  }
}
