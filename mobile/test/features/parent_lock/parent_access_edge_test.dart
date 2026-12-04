import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/parent_lock/data/fresh_install_guard.dart';
import 'package:grad_project/features/parent_lock/parent_lock.dart';
import 'package:grad_project/features/parent_lock/parent_lock_texts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'parent_lock_fakes.dart';

void main() {
  late InMemoryKeyValueStore store;
  late int openings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      FreshInstallGuard.installedFlagKey: true,
    });
    store = InMemoryKeyValueStore();
    openings = 0;
    await makeSetUpController(store: store);
  });

  Future<void> pumpChildPage(
    WidgetTester tester, {
    TextDirection direction = TextDirection.rtl,
  }) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ParentLockScope(
        services: makeTestServices(
          store: store,
          biometrics: FakeBiometrics(isOnPhone: false),
        ),
        child: MaterialApp(
          home: Directionality(
            textDirection: direction,
            child: ParentLockGate(
              child: ParentAccessEdge(
                onUnlocked: () async => openings++,
                child: const Scaffold(body: Text('child page')),
              ),
            ),
          ),
        ),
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

  final handle = find.byKey(ParentAccessEdge.handleKey);
  final lockPage = find.text(ParentLockTexts.unlockHint);

  testWidgets('the tab is on the left side in Arabic', (tester) async {
    await pumpChildPage(tester);

    expect(tester.getCenter(handle).dx, lessThan(50));
  });

  testWidgets('a tap does not open the lock', (tester) async {
    await pumpChildPage(tester);

    await tester.tap(handle);
    await tester.pumpAndSettle();

    expect(lockPage, findsNothing);
  });

  testWidgets('a short drag goes back and does not open', (tester) async {
    await pumpChildPage(tester);

    await tester.drag(handle, const Offset(40, 0));
    await tester.pumpAndSettle();

    expect(lockPage, findsNothing);
    expect(tester.getCenter(handle).dx, lessThan(50));
  });

  testWidgets('dragging outwards does not open', (tester) async {
    await pumpChildPage(tester);

    await tester.drag(handle, const Offset(-150, 0));
    await tester.pumpAndSettle();

    expect(lockPage, findsNothing);
  });

  testWidgets('a long drag inwards opens the lock', (tester) async {
    await pumpChildPage(tester);

    await tester.drag(handle, const Offset(150, 0));
    await tester.pumpAndSettle();

    expect(lockPage, findsOneWidget);
    expect(openings, 0);
  });

  testWidgets('the right PIN opens the parents area', (tester) async {
    await pumpChildPage(tester);

    await tester.drag(handle, const Offset(150, 0));
    await tester.pumpAndSettle();
    await typePin(tester, '1234');

    expect(openings, 1);
  });

  testWidgets('closing the lock does not open the parents area', (
    tester,
  ) async {
    await pumpChildPage(tester);

    await tester.drag(handle, const Offset(150, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();

    expect(openings, 0);
    expect(find.text('child page'), findsOneWidget);
  });

  testWidgets('in a left-to-right layout it sits on the right', (tester) async {
    await pumpChildPage(tester, direction: TextDirection.ltr);

    expect(tester.getCenter(handle).dx, greaterThan(350));
    await tester.drag(handle, const Offset(-150, 0));
    await tester.pumpAndSettle();

    expect(lockPage, findsOneWidget);
  });
}
