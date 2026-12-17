/// Google Sign-In ids for the optional parents' account.
///
/// They come from the Google Cloud console of the team's project (APIs &
/// Services > Credentials). Until they are filled in, the app works
/// normally, but signing in with Google shows an error.
class ParentLockConfig {
  const ParentLockConfig._();

  /// The "Web application" OAuth client id. Android needs it.
  static const String? googleServerClientId = null;

  /// The "iOS" OAuth client id. iOS needs it, together with its reversed id
  /// as a URL scheme in ios/Runner/Info.plist.
  static const String? googleIosClientId = null;
}
