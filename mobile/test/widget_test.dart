import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/app.dart';
import 'package:grad_project/app_shell.dart';
import 'package:grad_project/core/navigation/app_tab.dart';
import 'package:grad_project/core/navigation/app_tab_bar.dart';
import 'package:grad_project/features/Home/child_dashboard_screen.dart';
import 'package:grad_project/features/child_profile/data/child_profile_storage.dart';
import 'package:grad_project/features/child_profile/models/child_profile.dart';
import 'package:grad_project/features/communication/screens/communication_screen.dart';
import 'package:grad_project/features/parent_lock/data/fresh_install_guard.dart';
import 'package:grad_project/features/parent_lock/parent_lock.dart';
import 'package:grad_project/features/social_situations/screens/social_situations_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/parent_lock/parent_lock_fakes.dart';

void main() {
  // A phone-sized screen, so the tab bar is tested like on a real device.
  void useSmallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  // The app after the parents finished the lock setup (PIN 1234), with no
  // phone storage or plugins. The phone has no fingerprint, so the PIN is
  // asked.
  Future<void> pumpApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      FreshInstallGuard.installedFlagKey: true,
    });
    final store = InMemoryKeyValueStore();
    await makeSetUpController(store: store);
    await tester.pumpWidget(
      App(
        parentLockServices: makeTestServices(
          store: store,
          biometrics: FakeBiometrics(isOnPhone: false),
        ),
        // The questions about the child are answered too.
        childProfileStorage: InMemoryChildProfileStorage(
          const ChildProfile(gender: ChildGender.boy),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Drags the side tab of the child's page and types the PIN.
  Future<void> openParentsArea(WidgetTester tester) async {
    await tester.drag(
      find.byKey(ParentAccessEdge.handleKey),
      const Offset(150, 0),
    );
    await tester.pumpAndSettle();
    for (final digit in '1234'.split('')) {
      await tester.tap(find.widgetWithText(FilledButton, digit));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  Finder tabButton(AppTab tab) => find.descendant(
    of: find.byType(AppTabBar),
    matching: find.text(tab.label),
  );

  testWidgets('opens on the child page, not the parents area', (tester) async {
    useSmallPhone(tester);

    await pumpApp(tester);

    expect(find.byType(ChildDashboardScreen), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);
  });

  testWidgets('the parents area opens through the lock', (tester) async {
    useSmallPhone(tester);
    await pumpApp(tester);

    await openParentsArea(tester);

    expect(find.byType(AppShell), findsOneWidget);
  });

  testWidgets('going back from the parents area returns to the child', (
    tester,
  ) async {
    useSmallPhone(tester);
    await pumpApp(tester);
    await openParentsArea(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(AppShell), findsNothing);
    expect(find.byType(ChildDashboardScreen), findsOneWidget);
  });

  testWidgets('the settings button opens the parents settings', (tester) async {
    useSmallPhone(tester);
    await pumpApp(tester);
    await openParentsArea(tester);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(ParentSettingsScreen), findsOneWidget);
  });

  testWidgets('shows a tab for every section', (tester) async {
    useSmallPhone(tester);
    await pumpApp(tester);
    await openParentsArea(tester);

    for (final tab in AppTab.values) {
      expect(tabButton(tab), findsOneWidget);
    }
  });

  testWidgets('tapping a tab shows its page', (tester) async {
    useSmallPhone(tester);
    await pumpApp(tester);
    await openParentsArea(tester);

    await tester.tap(tabButton(AppTab.communication));
    await tester.pumpAndSettle();

    expect(find.byType(CommunicationScreen), findsOneWidget);
  });

  testWidgets('the social situations tab shows its screen', (tester) async {
    useSmallPhone(tester);
    await pumpApp(tester);
    await openParentsArea(tester);

    await tester.tap(tabButton(AppTab.socialSituations));
    await tester.pumpAndSettle();

    expect(find.byType(SocialSituationsScreen), findsOneWidget);
  });

  testWidgets('does not overflow when the text size is doubled', (
    tester,
  ) async {
    useSmallPhone(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpApp(tester);

    expect(tester.takeException(), isNull);
  });
}
