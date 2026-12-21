import 'package:flutter/material.dart';
import 'package:grad_project/core/stars/stars_manager.dart';

import 'app.dart';
import 'features/notifications/parent_notifications.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StarsManager.instance.init();
  runApp(const App());
  // The parents' reminders (group 13). Not awaited: the child's page opens
  // without waiting for them.
  ParentNotifications.instance.start();
}
