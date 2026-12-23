import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/child_follow_up/screens/questionnaire_invite_screen.dart';
import 'features/child_profile/child_profile_gate.dart';
import 'features/child_profile/data/child_profile_storage.dart';
import 'features/child_profile/data/shared_preferences_child_profile_storage.dart';
// التعديل: استيراد شاشة الطفل
import 'features/Home/child_dashboard_screen.dart';
import 'features/notifications/notification_tap_router.dart';
import 'features/opening/opening_gate.dart';
import 'features/parent_lock/parent_lock.dart';
import 'features/parents_tour/then_parents_tour.dart';

class App extends StatelessWidget {
  const App({
    super.key,
    this.parentLockServices,
    this.childProfileStorage,
    this.onOpened,
  });

  /// Leave empty to use the phone. Tests pass fakes here.
  final ParentLockServices? parentLockServices;

  /// Leave empty to use the phone. Tests pass an in-memory one here.
  final ChildProfileStorage? childProfileStorage;

  /// Runs once, when the opening scene is over.
  final VoidCallback? onOpened;

  @override
  Widget build(BuildContext context) {
    final profileStorage =
        childProfileStorage ?? SharedPreferencesChildProfileStorage();

    // Above MaterialApp, so every page can ask for the parents' lock.
    return ParentLockScope(
      services: parentLockServices,
      child: MaterialApp(
        // Lets a tapped notification open the parents' pages.
        navigatorKey: NotificationTapRouter.navigatorKey,
        debugShowCheckedModeBanner: false,
        title: AppConstants.appName,
        theme: AppTheme.light,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        // The opening scene plays first. Then the parents make a PIN, answer
        // the questions about their child, may answer the first
        // questionnaire and see a short tour of the app. After that the
        // child's page opens. All but the scene happens only once.
        home: OpeningGate(
          storage: profileStorage,
          onFinished: onOpened,
          child: ParentLockGate(
            child: ChildProfileGate(
              storage: profileStorage,
              afterSetup: (onDone) => ThenParentsTour(
                before: (next) => QuestionnaireInviteScreen(onDone: next),
                onDone: onDone,
              ),
              child: const ChildDashboardScreen(),
            ),
          ),
        ),
      ),
    );
  }
}
