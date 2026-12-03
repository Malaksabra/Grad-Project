import 'package:flutter/material.dart';
import 'package:grad_project/core/stars/stars_manager.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StarsManager.instance.init();
  runApp(const App());
}