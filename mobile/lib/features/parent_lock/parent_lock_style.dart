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
}
