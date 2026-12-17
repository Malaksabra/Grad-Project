import 'package:grad_project/features/parent_lock/data/account_service.dart';
import 'package:grad_project/features/parent_lock/data/app_data_wiper.dart';
import 'package:grad_project/features/parent_lock/data/biometric_authenticator.dart';
import 'package:grad_project/features/parent_lock/data/fresh_install_guard.dart';
import 'package:grad_project/features/parent_lock/data/key_value_store.dart';
import 'package:grad_project/features/parent_lock/data/local_pin_recovery_verifier.dart';
import 'package:grad_project/features/parent_lock/data/parent_lock_storage.dart';
import 'package:grad_project/features/parent_lock/logic/parent_lock_controller.dart';
import 'package:grad_project/features/parent_lock/logic/pin_hasher.dart';
import 'package:grad_project/features/parent_lock/models/linked_account.dart';
import 'package:grad_project/features/parent_lock/parent_lock_services.dart';

/// Keeps values in memory instead of the phone's secure storage.
class InMemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<void> deleteAll() async => values.clear();
}

class FakeBiometrics implements BiometricAuthenticator {
  FakeBiometrics({this.isOnPhone = true, this.willMatch = true});

  bool isOnPhone;
  bool willMatch;
  int requests = 0;

  @override
  Future<bool> isAvailable() async => isOnPhone;

  @override
  Future<bool> authenticate(String reason) async {
    requests++;
    return willMatch;
  }
}

class FakeAccountService implements AccountService {
  FakeAccountService([this.nextAccount]);

  LinkedAccount? nextAccount;
  int signOuts = 0;

  @override
  Future<LinkedAccount?> signIn() async => nextAccount;

  @override
  Future<void> signOut() async => signOuts++;
}

class FakeWiper implements AppDataWiper {
  FakeWiper(this.store);

  final InMemoryKeyValueStore store;
  int wipes = 0;

  @override
  Future<void> wipeAll() async {
    wipes++;
    await store.deleteAll();
  }
}

/// A clock the tests can move forward.
class FakeClock {
  DateTime time = DateTime(2026, 12, 2, 10);

  DateTime now() => time;

  void advance(Duration duration) => time = time.add(duration);
}

/// One iteration keeps the tests fast. The real app uses many more.
const PinHasher fastHasher = PinHasher(iterations: 1);

const LinkedAccount momAccount = LinkedAccount(
  id: 'google-id-123',
  email: 'mom@example.com',
);

ParentLockController makeController({
  required InMemoryKeyValueStore store,
  FakeBiometrics? biometrics,
  FakeClock? clock,
}) {
  final storage = ParentLockStorage(store);
  return ParentLockController(
    storage: storage,
    biometrics: biometrics ?? FakeBiometrics(),
    recoveryVerifier: LocalPinRecoveryVerifier(storage),
    hasher: fastHasher,
    now: (clock ?? FakeClock()).now,
  );
}

/// A controller that finished setup with [pin].
Future<ParentLockController> makeSetUpController({
  required InMemoryKeyValueStore store,
  String pin = '1234',
  FakeBiometrics? biometrics,
  FakeClock? clock,
  LinkedAccount? account,
}) async {
  final controller = makeController(
    store: store,
    biometrics: biometrics,
    clock: clock,
  );
  await controller.load();
  await controller.setPin(pin);
  if (account != null) await controller.linkAccount(account);
  await controller.completeSetup();
  return controller;
}

/// Services for widget tests, with no phone storage or plugins.
ParentLockServices makeTestServices({
  required InMemoryKeyValueStore store,
  FakeBiometrics? biometrics,
  FakeAccountService? accounts,
}) {
  return ParentLockServices(
    controller: makeController(store: store, biometrics: biometrics),
    accountService: accounts ?? FakeAccountService(),
    dataWiper: FakeWiper(store),
    freshInstallGuard: FreshInstallGuard(store),
  );
}
