import 'package:flutter/material.dart';

import '../../app_shell.dart';
import '../child_follow_up/logic/home_questionnaires.dart';
import '../child_follow_up/models/session_evaluation.dart';
import '../child_follow_up/screens/child_at_home_screen.dart';
import '../child_follow_up/screens/home_questionnaire_screen.dart';
import '../child_follow_up/screens/monthly_report_screen.dart';
import '../games/screens/games_screen.dart';
import '../parent_lock/parent_lock_scope.dart';
import '../parent_lock/require_parent_unlock.dart';
import 'logic/reminder_planner.dart';

/// Opens the right page when the parents tap a notification.
///
/// The parents' area always asks for its lock first (1.2), so a child who
/// taps a notification stays on the child's page. When the lock matches,
/// the parents' Home opens with the page of the notification on top:
///
/// * next week's game: the games section, where it is chosen;
/// * a questionnaire: the questionnaire, if it is open now, or else the
///   page of the answers before;
/// * the monthly report: its page.
class NotificationTapRouter {
  NotificationTapRouter._();

  /// Given to the app's MaterialApp, so a tap can open pages from outside
  /// any screen.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static bool _isOpening = false;

  // How long to wait for the app to be ready after a tap opened it.
  static const Duration _maxWait = Duration(seconds: 15);
  static const Duration _checkEvery = Duration(milliseconds: 200);

  /// Opens the page of [kind] behind the parents' lock. Never throws.
  static Future<void> open(ReminderKind kind) async {
    if (_isOpening) return;
    _isOpening = true;
    try {
      final context = await _readyContext();
      if (context == null || !context.mounted) return;
      final isUnlocked = await requireParentUnlock(context);
      if (!isUnlocked) return;

      final navigator = navigatorKey.currentState;
      if (navigator == null) return;
      // Back to the child's page first, so the parents' area opens once,
      // the same way the side tab opens it.
      navigator.popUntil((route) => route.isFirst);
      navigator.push(MaterialPageRoute<void>(builder: (_) => const AppShell()));
      navigator.push(MaterialPageRoute<void>(builder: (_) => _pageFor(kind)));
    } on Object {
      // The parents can still open the page from their area.
    } finally {
      _isOpening = false;
    }
  }

  static Widget _pageFor(ReminderKind kind) {
    switch (kind) {
      case ReminderKind.weeklyGame:
        return Builder(
          builder: (context) =>
              GamesScreen(onBack: () => Navigator.of(context).pop()),
        );
      case ReminderKind.firstQuestionnaire:
      case ReminderKind.monthlyQuestionnaire:
        final month = HomeQuestionnaires.instance.monthToAnswer(
          dateOnly(DateTime.now()),
        );
        return month == null
            ? const ChildAtHomeScreen()
            : HomeQuestionnaireScreen(month: month);
      case ReminderKind.reportReady:
        return const MonthlyReportScreen();
    }
  }

  // Waits until the app finished starting and its first setup is done, and
  // returns a context under the navigator. Null if it never gets there.
  static Future<BuildContext?> _readyContext() async {
    final deadline = DateTime.now().add(_maxWait);
    while (DateTime.now().isBefore(deadline)) {
      final context = navigatorKey.currentState?.overlay?.context;
      if (context != null && context.mounted) {
        final lock = ParentLockScope.servicesOf(context).controller;
        if (lock.isLoaded && lock.isSetupComplete && lock.hasPin) {
          await HomeQuestionnaires.instance.load();
          return context;
        }
        // Still setting up: a notification cannot be about anything yet.
        if (lock.isLoaded && !lock.isSetupComplete) return null;
      }
      await Future<void>.delayed(_checkEvery);
    }
    return null;
  }
}
