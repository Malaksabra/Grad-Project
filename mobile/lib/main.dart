import 'package:flutter/material.dart';
import 'package:grad_project/core/stars/stars_manager.dart';

import 'app.dart';
import 'features/notifications/parent_notifications.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StarsManager.instance.init();
  // The parents' reminders (group 13) start after the opening scene, so that
  // the phone's question about them does not cover it.
  runApp(App(onOpened: ParentNotifications.instance.start));
}
