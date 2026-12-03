/// What the rest of the app needs from the parents' lock.
///
/// - [ParentLockScope] and [ParentLockGate] are set up once in app.dart.
/// - Call [requireParentUnlock] every time someone opens the parents' area.
/// - Open [ParentSettingsScreen] from inside the parents' area.
library;

export 'parent_lock_gate.dart' show ParentLockGate;
export 'parent_lock_scope.dart' show ParentLockScope;
export 'parent_lock_services.dart' show ParentLockServices;
export 'require_parent_unlock.dart' show requireParentUnlock;
export 'screens/parent_settings_screen.dart' show ParentSettingsScreen;
