/// The optional account the parents linked to the app.
class LinkedAccount {
  const LinkedAccount({required this.id, required this.email});

  /// The account's unique id. It is what we compare when the PIN is
  /// forgotten, because an email can change.
  final String id;

  /// Shown to the parents so they know which account is linked.
  final String email;

  @override
  bool operator ==(Object other) =>
      other is LinkedAccount && other.id == id && other.email == email;

  @override
  int get hashCode => Object.hash(id, email);
}
