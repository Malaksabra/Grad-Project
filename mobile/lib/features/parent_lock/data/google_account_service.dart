import 'package:google_sign_in/google_sign_in.dart';

import '../models/linked_account.dart';
import '../parent_lock_config.dart';
import 'account_service.dart';

/// Signs in with Google.
///
/// It needs the app to be registered in Google Cloud first. See
/// [ParentLockConfig] for the ids.
class GoogleAccountService implements AccountService {
  GoogleAccountService({GoogleSignIn? googleSignIn})
    : _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final GoogleSignIn _googleSignIn;

  // Google Sign-In must be set up only once in the app's life.
  Future<void>? _initialization;

  Future<void> _initialize() => _initialization ??= _googleSignIn.initialize(
    clientId: ParentLockConfig.googleIosClientId,
    serverClientId: ParentLockConfig.googleServerClientId,
  );

  @override
  Future<LinkedAccount?> signIn() async {
    await _initialize();
    try {
      final account = await _googleSignIn.authenticate();
      return LinkedAccount(id: account.id, email: account.email);
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  @override
  Future<void> signOut() async {
    // Nothing to sign out of if sign-in was never used.
    if (_initialization == null) return;
    await _initialize();
    await _googleSignIn.signOut();
  }
}
