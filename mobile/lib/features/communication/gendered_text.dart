import '../child_profile/current_child.dart';
import '../child_profile/models/child_profile.dart';

/// A text that is said differently to a boy and to a girl (requirement 3.2),
/// for example "أنا عايز" and "أنا عايزة".
class GenderedText {
  const GenderedText({required this.boy, required this.girl});

  final String boy;
  final String girl;

  String of(ChildGender gender) {
    return switch (gender) {
      ChildGender.boy => boy,
      ChildGender.girl => girl,
    };
  }

  /// The words for the child using the app now. Read it while building, so a
  /// change in the parents' settings shows the next time a page opens.
  ///
  /// The parents answer before the child's page opens, so the boy's words
  /// are only a safe default (requirement 18.1).
  String get current =>
      of(CurrentChild.instance.value?.gender ?? ChildGender.boy);
}
