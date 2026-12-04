import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/stars/stars_manager.dart';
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
    // The stars are also kept in memory, so read them again (now zero)
    // instead of showing the old count until the app restarts.
    await StarsManager.instance.init();
  }
}
