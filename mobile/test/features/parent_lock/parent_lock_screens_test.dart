import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/parent_lock/data/fresh_install_guard.dart';
import 'package:grad_project/features/parent_lock/models/pin_check_result.dart';
import 'package:grad_project/features/parent_lock/models/unlock_method.dart';
import 'package:grad_project/features/parent_lock/parent_lock.dart';
import 'package:grad_project/features/parent_lock/parent_lock_texts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'parent_lock_fakes.dart';

void main() {
  late InMemoryKeyValueStore store;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      FreshInstallGuard.installedFlagKey: true,
    });
    store = InMemoryKeyValueStore();
  });

  Future<void> pumpLock(
    WidgetTester tester,
    ParentLockServices services, {
    Widget child = const Scaffold(body: Text('app home')),
  }) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ParentLockScope(
        services: services,
        child: MaterialApp(home: ParentLockGate(child: child)),
      ),
    );
    await tester.pump();
  }

  Future<void> typePin(WidgetTester tester, String pin) async {
    for (final digit in pin.split('')) {
      await tester.tap(find.widgetWithText(FilledButton, digit));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  group('setup', () {
    testWidgets('a new install must make a PIN first', (tester) async {
      await pumpLock(tester, makeTestServices(store: store));

      expect(find.text(ParentLockTexts.createPinTitle), findsOneWidget);
      expect(find.text('app home'), findsNothing);

      // The back button cannot skip it.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(ParentLockTexts.createPinTitle), findsOneWidget);
    });

    testWidgets('two different PINs start again', (tester) async {
      await pumpLock(tester, makeTestServices(store: store));

      await typePin(tester, '1234');
      expect(find.text(ParentLockTexts.confirmPinTitle), findsOneWidget);
      await typePin(tester, '9999');

      expect(find.text(ParentLockTexts.pinsDoNotMatch), findsOneWidget);
      expect(find.text(ParentLockTexts.createPinTitle), findsOneWidget);
    });

    testWidgets('PIN only and no account shows the warning', (tester) async {
      await pumpLock(
        tester,
        makeTestServices(
          store: store,
          biometrics: FakeBiometrics(isOnPhone: false),
        ),
      );

      await typePin(tester, '1234');
      await typePin(tester, '1234');
      expect(find.text(ParentLockTexts.accountTitle), findsOneWidget);

      await tester.tap(find.text(ParentLockTexts.notNow));
      await tester.pumpAndSettle();
      expect(find.text(ParentLockTexts.noRecoveryBody), findsOneWidget);

      await tester.tap(find.text(ParentLockTexts.understood));
      await tester.pumpAndSettle();
      expect(find.text('app home'), findsOneWidget);
    });

    testWidgets('with fingerprint, "not now" opens the app directly', (
      tester,
    ) async {
      await pumpLock(tester, makeTestServices(store: store));

      await typePin(tester, '1234');
      await typePin(tester, '1234');
      expect(find.text(ParentLockTexts.biometricsNote), findsOneWidget);
      await tester.tap(find.text(ParentLockTexts.notNow));
      await tester.pumpAndSettle();

      expect(find.text(ParentLockTexts.noRecoveryBody), findsNothing);
      expect(find.text('app home'), findsOneWidget);
    });

    testWidgets('signing in with Google links the account', (tester) async {
      final services = makeTestServices(
        store: store,
        accounts: FakeAccountService(momAccount),
      );
      await pumpLock(tester, services);

      await typePin(tester, '1234');
      await typePin(tester, '1234');
      await tester.tap(find.text(ParentLockTexts.signInWithGoogle));
      await tester.pumpAndSettle();

      expect(find.text('app home'), findsOneWidget);
      expect(services.controller.linkedAccount, momAccount);
    });
  });

  group('unlocking', () {
    bool? unlockResult;

    Widget openButton() => Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () async =>
              unlockResult = await requireParentUnlock(context),
          child: const Text('open parents area'),
        ),
      ),
    );

    setUp(() => unlockResult = null);

    Future<void> openLock(WidgetTester tester) async {
      await tester.tap(find.text('open parents area'));
      await tester.pumpAndSettle();
    }

    testWidgets('the fingerprint opens it with no PIN', (tester) async {
      final biometrics = FakeBiometrics();
      await makeSetUpController(store: store);
      await pumpLock(
        tester,
        makeTestServices(store: store, biometrics: biometrics),
        child: openButton(),
      );

      await openLock(tester);

      expect(biometrics.requests, 1);
      expect(unlockResult, isTrue);
    });

    testWidgets('a failed fingerprint leaves the PIN', (tester) async {
      await makeSetUpController(store: store);
      await pumpLock(
        tester,
        makeTestServices(
          store: store,
          biometrics: FakeBiometrics(willMatch: false),
        ),
        child: openButton(),
      );

      await openLock(tester);
      expect(find.text(ParentLockTexts.unlockHint), findsOneWidget);

      await typePin(tester, '1234');
      expect(unlockResult, isTrue);
    });

    testWidgets('it asks every time, with no grace period', (tester) async {
      await makeSetUpController(store: store);
      await pumpLock(
        tester,
        makeTestServices(
          store: store,
          biometrics: FakeBiometrics(isOnPhone: false),
        ),
        child: openButton(),
      );

      await openLock(tester);
      await typePin(tester, '1234');
      expect(unlockResult, isTrue);

      await openLock(tester);
      expect(find.text(ParentLockTexts.unlockHint), findsOneWidget);
    });

    testWidgets('a wrong PIN shows the tries left, closing returns false', (
      tester,
    ) async {
      await makeSetUpController(store: store);
      await pumpLock(
        tester,
        makeTestServices(
          store: store,
          biometrics: FakeBiometrics(isOnPhone: false),
        ),
        child: openButton(),
      );

      await openLock(tester);
      await typePin(tester, '0000');
      expect(find.text(ParentLockTexts.wrongPin(4)), findsOneWidget);

      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      expect(unlockResult, isFalse);
    });

    testWidgets('5 wrong PINs lock the keys', (tester) async {
      await makeSetUpController(store: store);
      await pumpLock(
        tester,
        makeTestServices(
          store: store,
          biometrics: FakeBiometrics(isOnPhone: false),
        ),
        child: openButton(),
      );

      await openLock(tester);
      for (var i = 0; i < 5; i++) {
        await typePin(tester, '0000');
      }

      expect(find.textContaining('محاولات غلط كتير'), findsOneWidget);
      final key = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, '1'),
      );
      expect(key.onPressed, isNull);
    });

    testWidgets('forgot PIN with no account explains the only way out', (
      tester,
    ) async {
      await makeSetUpController(store: store);
      await pumpLock(
        tester,
        makeTestServices(
          store: store,
          biometrics: FakeBiometrics(isOnPhone: false),
        ),
        child: openButton(),
      );

      await openLock(tester);
      await tester.tap(find.text(ParentLockTexts.forgotPin));
      await tester.pumpAndSettle();

      expect(find.text(ParentLockTexts.noRecoveryBody), findsOneWidget);
    });

    testWidgets('forgot PIN with the linked account makes a new PIN', (
      tester,
    ) async {
      await makeSetUpController(store: store, account: momAccount);
      final services = makeTestServices(
        store: store,
        biometrics: FakeBiometrics(isOnPhone: false),
        accounts: FakeAccountService(momAccount),
      );
      await pumpLock(tester, services, child: openButton());

      await openLock(tester);
      await tester.tap(find.text(ParentLockTexts.forgotPin));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ParentLockTexts.signInWithGoogle));
      await tester.pumpAndSettle();
      expect(find.text(ParentLockTexts.newPinTitle), findsOneWidget);

      await typePin(tester, '7777');
      await typePin(tester, '7777');

      expect(unlockResult, isTrue);
    });
  });

  group('deleting all data', () {
    Future<void> openSettingsAndWipe(WidgetTester tester) async {
      await tester.tap(find.text('settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ParentLockTexts.wipeData));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ParentLockTexts.wipe));
      await tester.pumpAndSettle();
    }

    Widget settingsButton() => Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ParentSettingsScreen()),
          ),
          child: const Text('settings'),
        ),
      ),
    );

    testWidgets('asks for the PIN even inside the parents area', (
      tester,
    ) async {
      await makeSetUpController(store: store);
      final services = makeTestServices(
        store: store,
        biometrics: FakeBiometrics(isOnPhone: false),
      );
      await pumpLock(tester, services, child: settingsButton());

      await openSettingsAndWipe(tester);
      expect(find.text(ParentLockTexts.confirmWipeTitle), findsOneWidget);

      // Going back without the PIN deletes nothing.
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      expect((services.dataWiper as FakeWiper).wipes, 0);
      expect(services.controller.isSetupComplete, isTrue);
    });

    testWidgets('with the right PIN, deletes and returns to setup', (
      tester,
    ) async {
      await makeSetUpController(store: store);
      final services = makeTestServices(
        store: store,
        biometrics: FakeBiometrics(isOnPhone: false),
      );
      await pumpLock(tester, services, child: settingsButton());

      await openSettingsAndWipe(tester);
      await typePin(tester, '1234');

      expect((services.dataWiper as FakeWiper).wipes, 1);
      expect(find.text(ParentLockTexts.createPinTitle), findsOneWidget);
    });
  });

  test('the lock message starts at 60 seconds, not 61', () {
    expect(
      ParentLockTexts.lockedFor(const Duration(minutes: 1)),
      contains('60 ثانية'),
    );
    expect(
      ParentLockTexts.lockedFor(const Duration(milliseconds: 200)),
      contains('1 ثانية'),
    );
  });

  group('PIN sheet', () {
    testWidgets('with the fingerprint off, the PIN shows in a bottom sheet', (
      tester,
    ) async {
      await makeSetUpController(store: store);
      await pumpLock(
        tester,
        makeTestServices(
          store: store,
          biometrics: FakeBiometrics(isOnPhone: false),
        ),
        child: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => requireParentUnlock(context),
              child: const Text('open parents area'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open parents area'));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsOneWidget);
      // The child's page stays under the sheet.
      expect(find.text('open parents area'), findsOneWidget);
    });

    testWidgets('forgot PIN with the fingerprint makes a new PIN', (
      tester,
    ) async {
      await makeSetUpController(store: store);
      final biometrics = FakeBiometrics(willMatch: false);
      final services = makeTestServices(store: store, biometrics: biometrics);
      bool? unlockResult;
      await pumpLock(
        tester,
        services,
        child: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  unlockResult = await requireParentUnlock(context),
              child: const Text('open parents area'),
            ),
          ),
        ),
      );

      // The fingerprint fails at first, so the PIN sheet shows.
      await tester.tap(find.text('open parents area'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ParentLockTexts.forgotPin));
      await tester.pumpAndSettle();
      expect(find.text(ParentLockTexts.recoveryBodyBiometrics), findsOneWidget);
      expect(find.text(ParentLockTexts.signInWithGoogle), findsNothing);

      biometrics.willMatch = true;
      await tester.tap(find.text(ParentLockTexts.confirmWithBiometrics));
      await tester.pumpAndSettle();
      await typePin(tester, '7777');
      await typePin(tester, '7777');

      expect(unlockResult, isTrue);
      expect(await services.controller.checkPin('7777'), isA<PinAccepted>());
    });
  });

  group('parents settings', () {
    Widget settingsButton() => Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ParentSettingsScreen()),
          ),
          child: const Text('settings'),
        ),
      ),
    );

    Future<void> openSettings(WidgetTester tester) async {
      await tester.tap(find.text('settings'));
      await tester.pumpAndSettle();
    }

    testWidgets('changing the PIN asks for the current one first', (
      tester,
    ) async {
      await makeSetUpController(store: store);
      final services = makeTestServices(
        store: store,
        biometrics: FakeBiometrics(isOnPhone: false),
      );
      await pumpLock(tester, services, child: settingsButton());
      await openSettings(tester);

      await tester.tap(find.text(ParentLockTexts.changePin));
      await tester.pumpAndSettle();
      expect(find.text(ParentLockTexts.changePinConfirmTitle), findsOneWidget);

      await typePin(tester, '1234');
      expect(find.text(ParentLockTexts.newPinTitle), findsOneWidget);
      await typePin(tester, '5555');
      await typePin(tester, '5555');

      expect(find.text(ParentLockTexts.pinChanged), findsOneWidget);
      expect(await services.controller.checkPin('5555'), isA<PinAccepted>());
    });

    testWidgets('closing the confirmation keeps the old PIN', (tester) async {
      await makeSetUpController(store: store);
      final services = makeTestServices(
        store: store,
        biometrics: FakeBiometrics(isOnPhone: false),
      );
      await pumpLock(tester, services, child: settingsButton());
      await openSettings(tester);

      await tester.tap(find.text(ParentLockTexts.changePin));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();

      expect(find.text(ParentLockTexts.newPinTitle), findsNothing);
      expect(services.controller.canSetPin, isFalse);
    });

    testWidgets('turning on the fingerprint warns first', (tester) async {
      final setUp = await makeSetUpController(store: store);
      await setUp.setUnlockMethod(UnlockMethod.pinOnly);
      final services = makeTestServices(store: store);
      await pumpLock(tester, services, child: settingsButton());
      await openSettings(tester);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(find.text(ParentLockTexts.biometricsWarning), findsOneWidget);

      await tester.tap(find.text(ParentLockTexts.cancel));
      await tester.pumpAndSettle();
      expect(services.controller.unlockMethod, UnlockMethod.pinOnly);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ParentLockTexts.turnOn));
      await tester.pumpAndSettle();
      expect(services.controller.unlockMethod, UnlockMethod.biometricsThenPin);
    });

    testWidgets('with no account, says the backup is off', (tester) async {
      await makeSetUpController(store: store);
      await pumpLock(
        tester,
        makeTestServices(store: store),
        child: settingsButton(),
      );
      await openSettings(tester);

      expect(find.text(ParentLockTexts.backupOff), findsOneWidget);
    });

    testWidgets('with a linked account, no backup warning', (tester) async {
      await makeSetUpController(store: store, account: momAccount);
      await pumpLock(
        tester,
        makeTestServices(store: store),
        child: settingsButton(),
      );
      await openSettings(tester);

      expect(find.text(ParentLockTexts.backupOff), findsNothing);
    });
  });
}
