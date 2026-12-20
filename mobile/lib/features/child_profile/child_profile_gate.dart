import 'package:flutter/material.dart';

import 'current_child.dart';
import 'data/child_profile_storage.dart';
import 'screens/child_profile_setup_screen.dart';

/// Shows the questions about the child until the parents answered them, and
/// [child] after that. It sits under the parents' lock, so the questions come
/// right after the PIN on the first launch.
class ChildProfileGate extends StatefulWidget {
  const ChildProfileGate({
    super.key,
    required this.storage,
    required this.child,
    this.afterSetup,
  });

  final ChildProfileStorage storage;
  final Widget child;

  /// A page shown once, right after the questions were answered and before
  /// [child]. It calls the function it gets when it is done.
  final Widget Function(VoidCallback onDone)? afterSetup;

  @override
  State<ChildProfileGate> createState() => _ChildProfileGateState();
}

class _ChildProfileGateState extends State<ChildProfileGate> {
  // Null while the saved answers are being read.
  bool? _hasProfile;
  bool _isAfterSetup = false;

  @override
  void initState() {
    super.initState();
    widget.storage.read().then((profile) {
      CurrentChild.instance.value = profile;
      if (mounted) setState(() => _hasProfile = profile != null);
    });
  }

  @override
  Widget build(BuildContext context) {
    return switch (_hasProfile) {
      null => const Scaffold(body: Center(child: CircularProgressIndicator())),
      false => ChildProfileSetupScreen(
        storage: widget.storage,
        onDone: (profile) {
          CurrentChild.instance.value = profile;
          setState(() {
            _hasProfile = true;
            _isAfterSetup = widget.afterSetup != null;
          });
        },
      ),
      true when _isAfterSetup => widget.afterSetup!(
        () => setState(() => _isAfterSetup = false),
      ),
      true => widget.child,
    };
  }
}
