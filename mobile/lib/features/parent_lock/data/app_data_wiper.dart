import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/stars/stars_manager.dart';
import '../../Home/home_progress.dart';
import '../../child_follow_up/logic/home_questionnaires.dart';
import '../../child_follow_up/logic/session_evaluations.dart';
import 'fresh_install_guard.dart';
import 'key_value_store.dart';

/// Deletes all the data the app saved on the phone.
abstract interface class AppDataWiper {
  Future<void> wipeAll();
}

/// Deletes the app's settings and progress (SharedPreferences) and
/// everything in secure storage, the PIN and the linked account included.
class DeviceAppDataWiper implements AppDataWiper {
  DeviceAppDataWiper(this._secureStore);

  final KeyValueStore _secureStore;

  @override
  Future<void> wipeAll() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.clear();
    await _secureStore.deleteAll();
    // The app is still installed, so the next start must not be treated as
    // a fresh install.
    await preferences.setBool(FreshInstallGuard.installedFlagKey, true);
    // Some data is also kept in memory. Clear it too, or the old values
    // stay on screen until the app restarts, and the next save writes them
    // back.
    await StarsManager.instance.init();
    SessionEvaluations.instance.clear();
    HomeQuestionnaires.instance.clear();
    HomeProgress.instance.clear();
  }
}
