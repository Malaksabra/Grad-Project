import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/parent_lock/logic/parent_lock_controller.dart';
import 'package:grad_project/features/parent_lock/models/linked_account.dart';
import 'package:grad_project/features/parent_lock/models/pin_check_result.dart';
import 'package:grad_project/features/parent_lock/models/recovery_check.dart';
import 'package:grad_project/features/parent_lock/models/unlock_method.dart';

import 'parent_lock_fakes.dart';

void main() {
  late InMemoryKeyValueStore store;
  late FakeClock clock;

  setUp(() {
    store = InMemoryKeyValueStore();
    clock = FakeClock();
  });

  Future<void> enterWrongPin(ParentLockController controller, int times) async {
    for (var i = 0; i < times; i++) {
      await controller.checkPin('0000');
    }
  }

  group('setup', () {
    test('a new install needs setup', () async {
      final controller = makeController(store: store);
      await controller.load();

      expect(controller.isSetupComplete, isFalse);
      expect(controller.hasPin, isFalse);
    });

    test('setup cannot finish without a PIN', () async {
      final controller = makeController(store: store);
      await controller.load();

      expect(controller.completeSetup, throwsStateError);
      expect(controller.isSetupComplete, isFalse);
    });

    test('only 4 digits are a valid PIN', () async {
      final controller = makeController(store: store);
      await controller.load();

      for (final pin in ['123', '12345', '12a4', '', '١٢٣٤']) {
        expect(ParentLockController.isValidPin(pin), isFalse, reason: pin);
        expect(() => controller.setPin(pin), throwsArgumentError);
      }
      expect(ParentLockController.isValidPin('0123'), isTrue);
    });

    test('the PIN is saved as a hash, not as text', () async {
      await makeSetUpController(store: store, pin: '8642');

      expect(store.values.values.join(' '), isNot(contains('8642')));
    });

    test('setup stays done after the app restarts', () async {
      await makeSetUpController(store: store);
      final restarted = makeController(store: store);
      await restarted.load();

      expect(restarted.isSetupComplete, isTrue);
      expect(await restarted.checkPin('1234'), isA<PinAccepted>());
    });

    test('a setup stopped before the end starts again', () async {
      final controller = makeController(store: store);
      await controller.load();
      await controller.setPin('1234');
      // The app closes before completeSetup.
      final restarted = makeController(store: store);
      await restarted.load();

      expect(restarted.isSetupComplete, isFalse);
      expect(restarted.canSetPin, isTrue);
    });

    test('after setup the PIN cannot be replaced without recovery', () async {
      final controller = await makeSetUpController(store: store);

      expect(controller.canSetPin, isFalse);
      expect(() => controller.setPin('9999'), throwsStateError);
    });
  });

  group('PIN attempts', () {
    test('a wrong PIN tells how many tries are left', () async {
      final controller = await makeSetUpController(store: store, clock: clock);

      final result = await controller.checkPin('0000');

      expect(result, isA<PinRejected>());
      expect((result as PinRejected).attemptsLeft, 4);
    });

    test('the 5th wrong PIN locks entry for one minute', () async {
      final controller = await makeSetUpController(store: store, clock: clock);
      await enterWrongPin(controller, 4);

      final result = await controller.checkPin('0000');

      expect(result, isA<PinLocked>());
      expect((result as PinLocked).remaining, const Duration(minutes: 1));
    });

    test('while locked, even the right PIN is not accepted', () async {
      final controller = await makeSetUpController(store: store, clock: clock);
      await enterWrongPin(controller, 5);
      clock.advance(const Duration(seconds: 30));

      final result = await controller.checkPin('1234');

      expect(result, isA<PinLocked>());
      expect((result as PinLocked).remaining, const Duration(seconds: 30));
    });

    test('after the minute, the right PIN works again', () async {
      final controller = await makeSetUpController(store: store, clock: clock);
      await enterWrongPin(controller, 5);
      clock.advance(const Duration(minutes: 1));

      expect(controller.lockRemaining(), isNull);
      expect(await controller.checkPin('1234'), isA<PinAccepted>());
    });

    test('after the minute, counting starts again from 5 tries', () async {
      final controller = await makeSetUpController(store: store, clock: clock);
      await enterWrongPin(controller, 5);
      clock.advance(const Duration(minutes: 1));

      final result = await controller.checkPin('0000');

      expect((result as PinRejected).attemptsLeft, 4);
    });

    test('closing and opening the app keeps the lock', () async {
      final controller = await makeSetUpController(store: store, clock: clock);
      await enterWrongPin(controller, 5);

      final restarted = makeController(store: store, clock: clock);
      await restarted.load();

      expect(restarted.lockRemaining(), const Duration(minutes: 1));
      expect(await restarted.checkPin('1234'), isA<PinLocked>());
    });

    test('closing and opening the app keeps the wrong tries count', () async {
      final controller = await makeSetUpController(store: store, clock: clock);
      await enterWrongPin(controller, 3);

      final restarted = makeController(store: store, clock: clock);
      await restarted.load();
      final result = await restarted.checkPin('0000');

      expect((result as PinRejected).attemptsLeft, 1);
    });

    test('the right PIN resets the wrong tries count', () async {
      final controller = await makeSetUpController(store: store, clock: clock);
      await enterWrongPin(controller, 4);
      await controller.checkPin('1234');

      final result = await controller.checkPin('0000');

      expect((result as PinRejected).attemptsLeft, 4);
    });

    test('moving the clock back cannot make the lock longer', () async {
      final controller = await makeSetUpController(store: store, clock: clock);
      await enterWrongPin(controller, 5);
      clock.advance(const Duration(hours: -3));

      expect(controller.lockRemaining(), const Duration(minutes: 1));
    });
  });

  group('fingerprint or face', () {
    test('is offered first when the phone has it', () async {
      final controller = await makeSetUpController(store: store);

      expect(await controller.shouldOfferBiometrics(), isTrue);
      expect(await controller.unlockWithBiometrics('test'), isTrue);
    });

    test('is not offered when the phone has none: PIN is used', () async {
      final biometrics = FakeBiometrics(isOnPhone: false);
      final controller = await makeSetUpController(
        store: store,
        biometrics: biometrics,
      );

      expect(await controller.shouldOfferBiometrics(), isFalse);
      expect(await controller.unlockWithBiometrics('test'), isFalse);
      expect(biometrics.requests, 0);
    });

    test('is not asked for when the parents chose PIN only', () async {
      final biometrics = FakeBiometrics();
      final controller = await makeSetUpController(
        store: store,
        biometrics: biometrics,
      );
      await controller.setUnlockMethod(UnlockMethod.pinOnly);

      expect(await controller.shouldOfferBiometrics(), isFalse);
      expect(await controller.unlockWithBiometrics('test'), isFalse);
      expect(biometrics.requests, 0);
    });

    test('the PIN-only choice is kept after a restart', () async {
      final controller = await makeSetUpController(store: store);
      await controller.setUnlockMethod(UnlockMethod.pinOnly);

      final restarted = makeController(store: store);
      await restarted.load();

      expect(restarted.unlockMethod, UnlockMethod.pinOnly);
    });

    test('a failed match falls back to the PIN', () async {
      final controller = await makeSetUpController(
        store: store,
        biometrics: FakeBiometrics(willMatch: false),
      );

      expect(await controller.unlockWithBiometrics('test'), isFalse);
      expect(await controller.checkPin('1234'), isA<PinAccepted>());
    });

    test('a match forgives earlier wrong PINs', () async {
      final controller = await makeSetUpController(store: store, clock: clock);
      await enterWrongPin(controller, 5);

      await controller.unlockWithBiometrics('test');

      expect(controller.lockRemaining(), isNull);
      expect(controller.failedAttempts, 0);
    });
  });

  group('forgotten PIN', () {
    test('the linked account can make a new PIN', () async {
      final controller = await makeSetUpController(
        store: store,
        account: momAccount,
      );

      final result = await controller.verifyRecoveryAccount(momAccount);
      await controller.setPin('5555');

      expect(result, RecoveryCheck.matches);
      expect(await controller.checkPin('5555'), isA<PinAccepted>());
      expect(await controller.checkPin('1234'), isA<PinRejected>());
    });

    test('a new PIN is allowed only once per recovery', () async {
      final controller = await makeSetUpController(
        store: store,
        account: momAccount,
      );
      await controller.verifyRecoveryAccount(momAccount);
      await controller.setPin('5555');

      expect(() => controller.setPin('6666'), throwsStateError);
    });

    test('another account cannot make a new PIN', () async {
      final controller = await makeSetUpController(
        store: store,
        account: momAccount,
      );

      final result = await controller.verifyRecoveryAccount(
        const LinkedAccount(id: 'someone-else', email: 'mom@example.com'),
      );

      expect(result, RecoveryCheck.differentAccount);
      expect(() => controller.setPin('5555'), throwsStateError);
    });

    test('with no linked account, recovery is not possible', () async {
      final controller = await makeSetUpController(store: store);

      final result = await controller.verifyRecoveryAccount(momAccount);

      expect(result, RecoveryCheck.noLinkedAccount);
      expect(controller.canSetPin, isFalse);
    });

    test('recovery works while PIN entry is locked, and opens it', () async {
      final controller = await makeSetUpController(
        store: store,
        clock: clock,
        account: momAccount,
      );
      await enterWrongPin(controller, 5);

      await controller.verifyRecoveryAccount(momAccount);

      expect(controller.lockRemaining(), isNull);
    });

    test('unlinking the account removes the way to recover', () async {
      final controller = await makeSetUpController(
        store: store,
        account: momAccount,
      );
      await controller.unlinkAccount();

      final restarted = makeController(store: store);
      await restarted.load();

      expect(restarted.hasLinkedAccount, isFalse);
      expect(
        await restarted.verifyRecoveryAccount(momAccount),
        RecoveryCheck.noLinkedAccount,
      );
    });
  });

  group('deleting all data', () {
    test('does nothing when the identity is not confirmed', () async {
      final controller = await makeSetUpController(store: store);
      final wiper = FakeWiper(store);

      final isWiped = await controller.wipeAllData(
        confirmIdentity: () async => false,
        wiper: wiper,
      );

      expect(isWiped, isFalse);
      expect(wiper.wipes, 0);
      expect(controller.isSetupComplete, isTrue);
    });

    test('asks for confirmation every time', () async {
      final controller = await makeSetUpController(store: store);
      var confirmations = 0;

      await controller.wipeAllData(
        confirmIdentity: () async {
          confirmations++;
          return false;
        },
        wiper: FakeWiper(store),
      );
      await controller.wipeAllData(
        confirmIdentity: () async {
          confirmations++;
          return false;
        },
        wiper: FakeWiper(store),
      );

      expect(confirmations, 2);
    });

    test('after confirming, deletes everything and needs setup', () async {
      final controller = await makeSetUpController(
        store: store,
        account: momAccount,
      );
      final wiper = FakeWiper(store);

      final isWiped = await controller.wipeAllData(
        confirmIdentity: () async => true,
        wiper: wiper,
      );

      expect(isWiped, isTrue);
      expect(wiper.wipes, 1);
      expect(controller.isSetupComplete, isFalse);
      expect(controller.hasPin, isFalse);
      expect(controller.hasLinkedAccount, isFalse);
      expect(store.values, isEmpty);
    });
  });

  test('broken saved data shows an error instead of crashing', () async {
    final controller = makeController(store: _BrokenStore());

    await controller.load();

    expect(controller.isLoaded, isTrue);
    expect(controller.hasLoadError, isTrue);
  });

  group('changing the PIN', () {
    test('needs the identity confirmed first', () async {
      final controller = await makeSetUpController(store: store);

      final isAllowed = await controller.allowPinChange(
        confirmIdentity: () async => false,
      );

      expect(isAllowed, isFalse);
      expect(controller.canSetPin, isFalse);
      expect(() => controller.setPin('5555'), throwsStateError);
    });

    test('after confirming, the new PIN replaces the old one', () async {
      final controller = await makeSetUpController(store: store);

      await controller.allowPinChange(confirmIdentity: () async => true);
      await controller.setPin('5555');

      expect(await controller.checkPin('5555'), isA<PinAccepted>());
      expect(await controller.checkPin('1234'), isA<PinRejected>());
      // Allowed once only.
      expect(controller.canSetPin, isFalse);
    });

    test('leaving without a new PIN takes the permission back', () async {
      final controller = await makeSetUpController(store: store);

      await controller.allowPinChange(confirmIdentity: () async => true);
      controller.cancelNewPin();

      expect(controller.canSetPin, isFalse);
    });
  });

  group('forgotten PIN with fingerprint or face', () {
    test('a match allows a new PIN', () async {
      final controller = await makeSetUpController(store: store);

      expect(await controller.verifyRecoveryWithBiometrics('reason'), isTrue);
      await controller.setPin('5555');

      expect(await controller.checkPin('5555'), isA<PinAccepted>());
    });

    test('no match, no new PIN', () async {
      final controller = await makeSetUpController(
        store: store,
        biometrics: FakeBiometrics(willMatch: false),
      );

      expect(await controller.verifyRecoveryWithBiometrics('reason'), isFalse);
      expect(controller.canSetPin, isFalse);
    });

    test('not possible when the parents chose PIN only', () async {
      final biometrics = FakeBiometrics();
      final controller = await makeSetUpController(
        store: store,
        biometrics: biometrics,
      );
      await controller.setUnlockMethod(UnlockMethod.pinOnly);

      expect(await controller.verifyRecoveryWithBiometrics('reason'), isFalse);
      expect(biometrics.requests, 0);
      expect(controller.canSetPin, isFalse);
    });
  });
}

class _BrokenStore extends InMemoryKeyValueStore {
  @override
  Future<String?> read(String key) async => throw Exception('keystore broken');
}
