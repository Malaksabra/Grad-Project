import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/child_profile/data/shared_preferences_child_profile_storage.dart';
import 'package:grad_project/features/child_profile/models/child_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('nothing is saved before the questions are answered', () async {
    expect(await SharedPreferencesChildProfileStorage().read(), isNull);
  });

  test('keeps the gender and the name', () async {
    const profile = ChildProfile(gender: ChildGender.girl, name: 'ملك');
    await SharedPreferencesChildProfileStorage().write(profile);

    expect(await SharedPreferencesChildProfileStorage().read(), profile);
  });

  test('saving without a name clears an old name', () async {
    final storage = SharedPreferencesChildProfileStorage();
    await storage.write(
      const ChildProfile(gender: ChildGender.boy, name: 'أحمد'),
    );
    await storage.write(const ChildProfile(gender: ChildGender.boy));

    expect(await storage.read(), const ChildProfile(gender: ChildGender.boy));
  });
}
