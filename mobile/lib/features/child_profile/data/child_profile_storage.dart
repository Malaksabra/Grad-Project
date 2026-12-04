import '../models/child_profile.dart';

/// Where the child's gender and name are kept.
///
/// They belong to a child, so they stay on the phone and are never sent
/// anywhere. The screens only know this interface, so the way of saving can
/// change later without touching them.
abstract class ChildProfileStorage {
  /// The saved profile, or null if the parents did not answer yet.
  Future<ChildProfile?> read();

  Future<void> write(ChildProfile profile);
}

/// Keeps the profile in memory only, so it is forgotten when the app closes.
/// Useful in tests, where nothing should be saved on a real phone.
class InMemoryChildProfileStorage implements ChildProfileStorage {
  InMemoryChildProfileStorage([this._saved]);

  ChildProfile? _saved;

  @override
  Future<ChildProfile?> read() async => _saved;

  @override
  Future<void> write(ChildProfile profile) async {
    _saved = profile;
  }
}
