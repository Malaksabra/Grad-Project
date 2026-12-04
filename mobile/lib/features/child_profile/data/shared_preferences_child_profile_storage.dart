import 'package:shared_preferences/shared_preferences.dart';

import '../models/child_profile.dart';
import 'child_profile_storage.dart';

/// Saves the profile on the phone, so the questions are asked only once.
class SharedPreferencesChildProfileStorage implements ChildProfileStorage {
  static const String _genderKey = 'child_profile_gender';
  static const String _nameKey = 'child_profile_name';

  @override
  Future<ChildProfile?> read() async {
    final preferences = await SharedPreferences.getInstance();
    final gender = ChildGender.values
        .where((value) => value.name == preferences.getString(_genderKey))
        .firstOrNull;
    // The gender is the one required answer: without it there is no profile.
    if (gender == null) return null;

    return ChildProfile(gender: gender, name: preferences.getString(_nameKey));
  }

  @override
  Future<void> write(ChildProfile profile) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_genderKey, profile.gender.name);
    final name = profile.name;
    if (name == null) {
      await preferences.remove(_nameKey);
    } else {
      await preferences.setString(_nameKey, name);
    }
  }
}
