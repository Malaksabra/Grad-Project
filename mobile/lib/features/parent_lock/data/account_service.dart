import '../models/linked_account.dart';

/// Signs the parents in to their optional account.
abstract interface class AccountService {
  /// Shows the sign-in. Returns null when the parents cancel.
  Future<LinkedAccount?> signIn();

  Future<void> signOut();
}
