/// Sizes used by the parents' lock screens.
class ParentLockStyle {
  const ParentLockStyle._();

  /// Big keys, so the PIN is easy to type.
  static const double pinKeySize = 72;
  static const double pinKeyGap = 14;
  static const double pinDotSize = 18;
  static const double pinDotGap = 16;

  static const double screenPadding = 24;
  static const double gap = 16;
  static const double smallGap = 8;

  /// Keeps the content readable on tablets.
  static const double maxContentWidth = 420;
  static const double headerIconSize = 56;

  // The small tab on the side of the child's page.
  static const double handleWidth = 26;
  static const double handleHeight = 84;

  /// How far the tab can be dragged in.
  static const double handleMaxDrag = 120;

  /// How far it must be dragged before the lock opens.
  static const double handleOpenDistance = 90;
}
