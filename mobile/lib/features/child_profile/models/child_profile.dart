import '../../../core/child/child_gender.dart';

export '../../../core/child/child_gender.dart';

/// What the parents tell the app about their child on the first launch.
class ChildProfile {
  const ChildProfile({required this.gender, this.name});

  final ChildGender gender;

  // Null when the parents skipped the name.
  final String? name;

  @override
  bool operator ==(Object other) =>
      other is ChildProfile && other.gender == gender && other.name == name;

  @override
  int get hashCode => Object.hash(gender, name);
}
