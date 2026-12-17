import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/core/stars/stars_manager.dart';
import 'package:grad_project/features/parent_lock/data/app_data_wiper.dart';
import 'package:grad_project/features/parent_lock/data/fresh_install_guard.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'parent_lock_fakes.dart';

void main() {
  test(
    'the first start after installing clears an old PIN (iOS Keychain)',
    () async {
      SharedPreferences.setMockInitialValues({});
      final store = InMemoryKeyValueStore()
        ..values['parent_lock_pin_record'] = 'old record';

      await FreshInstallGuard(store).run();

      expect(store.values, isEmpty);
    },
  );

  test('later starts keep the PIN', () async {
    SharedPreferences.setMockInitialValues({});
    final store = InMemoryKeyValueStore();
    await FreshInstallGuard(store).run();
    store.values['parent_lock_pin_record'] = 'current record';

    await FreshInstallGuard(store).run();

    expect(store.values['parent_lock_pin_record'], 'current record');
  });

  test('deleting all data clears both storages', () async {
    SharedPreferences.setMockInitialValues({'games_selected_level': 2});
    final store = InMemoryKeyValueStore()
      ..values['parent_lock_pin_record'] = 'record';

    await DeviceAppDataWiper(store).wipeAll();

    final preferences = await SharedPreferences.getInstance();
    expect(store.values, isEmpty);
    expect(preferences.getInt('games_selected_level'), isNull);
  });

  test('deleting all data resets the stars shown right away', () async {
    SharedPreferences.setMockInitialValues({'stars_total_v1': 12});
    await StarsManager.instance.init();
    expect(StarsManager.instance.totalStars, 12);

    await DeviceAppDataWiper(InMemoryKeyValueStore()).wipeAll();

    expect(StarsManager.instance.totalStars, 0);
  });

  test(
    'after deleting all data, the next start is not a fresh install',
    () async {
      SharedPreferences.setMockInitialValues({});
      final store = InMemoryKeyValueStore();
      await DeviceAppDataWiper(store).wipeAll();
      store.values['parent_lock_pin_record'] = 'new record';

      await FreshInstallGuard(store).run();

      expect(store.values['parent_lock_pin_record'], 'new record');
    },
  );
}
