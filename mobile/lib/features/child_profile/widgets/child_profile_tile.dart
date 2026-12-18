import 'package:flutter/material.dart';

import '../child_profile_texts.dart';
import '../current_child.dart';
import '../data/child_profile_storage.dart';
import '../data/shared_preferences_child_profile_storage.dart';
import '../models/child_profile.dart';
import '../screens/child_profile_setup_screen.dart';

/// A row for the parents' settings: shows the child's gender and name, and
/// opens the questions to change them.
class ChildProfileTile extends StatefulWidget {
  const ChildProfileTile({super.key, this.storage});

  /// Leave empty to use the phone. Tests pass an in-memory one here.
  final ChildProfileStorage? storage;

  @override
  State<ChildProfileTile> createState() => _ChildProfileTileState();
}

class _ChildProfileTileState extends State<ChildProfileTile> {
  late final ChildProfileStorage _storage =
      widget.storage ?? SharedPreferencesChildProfileStorage();
  ChildProfile? _profile;

  @override
  void initState() {
    super.initState();
    _storage
        .read()
        .then((profile) {
          if (mounted) setState(() => _profile = profile);
        })
        // Unreadable answers show as not answered yet; editing saves new ones.
        .catchError((Object _) {});
  }

  Future<void> _edit() async {
    final edited = await Navigator.of(context).push<ChildProfile>(
      MaterialPageRoute(
        builder: (pageContext) => ChildProfileSetupScreen(
          storage: _storage,
          initialProfile:
              _profile ?? const ChildProfile(gender: ChildGender.boy),
          onDone: (profile) => Navigator.of(pageContext).pop(profile),
        ),
      ),
    );
    if (edited == null) return;
    CurrentChild.instance.value = edited;
    if (mounted) setState(() => _profile = edited);
  }

  String get _summary {
    final profile = _profile;
    if (profile == null) return ChildProfileTexts.notAnswered;
    final gender = profile.gender == ChildGender.boy
        ? ChildProfileTexts.boy
        : ChildProfileTexts.girl;
    return '$gender · ${profile.name ?? ChildProfileTexts.noName}';
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.child_care_rounded),
      title: const Text(ChildProfileTexts.editTitle),
      subtitle: Text(_summary),
      trailing: const Icon(Icons.chevron_left_rounded),
      onTap: _edit,
    );
  }
}
