import 'package:flutter/foundation.dart';

import 'models/child_profile.dart';

/// The child using the app now, kept in memory so every page shows the same
/// name and plays the right voice, and changes at once when the parents edit
/// it. The answers themselves are saved by ChildProfileStorage.
class CurrentChild extends ValueNotifier<ChildProfile?> {
  CurrentChild._() : super(null);

  static final CurrentChild instance = CurrentChild._();
}
