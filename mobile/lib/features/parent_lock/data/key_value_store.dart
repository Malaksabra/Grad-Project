/// A small place to keep text values by key.
///
/// The lock uses the phone's secure storage through this, so the logic can
/// be tested with a simple in-memory store.
abstract interface class KeyValueStore {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> delete(String key);

  /// Removes every value this store keeps.
  Future<void> deleteAll();
}
