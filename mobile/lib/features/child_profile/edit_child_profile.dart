import 'package:flutter/material.dart';

import 'current_child.dart';
import 'data/child_profile_storage.dart';
import 'data/shared_preferences_child_profile_storage.dart';
import 'models/child_profile.dart';
import 'screens/child_profile_setup_screen.dart';

/// Opens the child's details for the parents to change. Every page then
/// follows the new ones. Gives null when nothing was saved.
Future<ChildProfile?> editChildProfile(
  BuildContext context, {
  required ChildProfile? profile,
  ChildProfileStorage? storage,
}) async {
  final edited = await Navigator.of(context).push<ChildProfile>(
    MaterialPageRoute(
      builder: (pageContext) => ChildProfileSetupScreen(
        storage: storage ?? SharedPreferencesChildProfileStorage(),
        initialProfile: profile ?? const ChildProfile(gender: ChildGender.boy),
        onDone: (profile) => Navigator.of(pageContext).pop(profile),
      ),
    ),
  );
  if (edited != null) CurrentChild.instance.value = edited;
  return edited;
}
