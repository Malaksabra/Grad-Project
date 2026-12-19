/// What the rest of the app needs from the parents' lock.
///
/// - [ParentLockScope] and [ParentLockGate] are set up once in app.dart.
/// - Wrap the child's page with [ParentAccessEdge]: dragging its side tab
///   opens the lock.
/// - Call [requireParentUnlock] every time someone opens the parents' area.
/// - Show [ParentRelockScreen] when a page that was handed to someone else
///   closes, before the parents' area shows again.
/// - Open [ParentSettingsScreen] from inside the parents' area.
library;

export 'parent_lock_gate.dart' show ParentLockGate;
export 'parent_lock_scope.dart' show ParentLockScope;
export 'parent_lock_services.dart' show ParentLockServices;
export 'require_parent_unlock.dart' show requireParentUnlock;
export 'screens/parent_relock_screen.dart' show ParentRelockScreen;
export 'screens/parent_settings_screen.dart' show ParentSettingsScreen;
export 'widgets/parent_access_edge.dart' show ParentAccessEdge;
