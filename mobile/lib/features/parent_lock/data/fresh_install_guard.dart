import 'package:shared_preferences/shared_preferences.dart';

import 'key_value_store.dart';

/// Clears an old PIN left from a previous install.
///
/// On iOS the Keychain is kept when the app is deleted, so a reinstalled app
/// would still find the old PIN. The normal app files (SharedPreferences)
/// are deleted with the app, so a missing flag there means this is the first
/// start after installing.
class FreshInstallGuard {
  FreshInstallGuard(this._secureStore);

  final KeyValueStore _secureStore;

  static const String installedFlagKey = 'parent_lock_installed';

  Future<void> run() async {
    final preferences = await SharedPreferences.getInstance();
    if (preferences.getBool(installedFlagKey) ?? false) return;
    await _secureStore.deleteAll();
    await preferences.setBool(installedFlagKey, true);
  }
}
