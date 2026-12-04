import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
// التعديل: استيراد شاشة الطفل
import 'features/Home/child_dashboard_screen.dart';
import 'features/parent_lock/parent_lock.dart';

class App extends StatelessWidget {
  const App({super.key, this.parentLockServices});

  /// Leave empty to use the phone. Tests pass fakes here.
  final ParentLockServices? parentLockServices;

  @override
  Widget build(BuildContext context) {
    // Above MaterialApp, so every page can ask for the parents' lock.
    return ParentLockScope(
      services: parentLockServices,
      child: MaterialApp(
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
        // The parents make a PIN before anything else.
        home: const ParentLockGate(child: ChildDashboardScreen()),
      ),
    );
  }
}
