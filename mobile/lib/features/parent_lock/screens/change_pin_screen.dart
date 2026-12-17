import 'package:flutter/material.dart';

import '../logic/parent_lock_controller.dart';
import '../parent_lock_scope.dart';
import '../parent_lock_texts.dart';
import '../widgets/lock_header.dart';
import '../widgets/pin_creation_view.dart';

/// Makes a new PIN twice. Open it only after
/// ParentLockController.allowPinChange returned true. Closes with true when
/// the new PIN is saved.
class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({super.key});

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> {
  late final ParentLockController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ParentLockScope.servicesOf(context).controller;
  }

  @override
  void dispose() {
    // Leaving without a new PIN must not leave a new PIN allowed.
    _controller.cancelNewPin();
    super.dispose();
  }

  Future<void> _onNewPin(String pin) async {
    await _controller.setPin(pin);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(ParentLockTexts.changePin),
        centerTitle: true,
      ),
      body: LockPageBody(
        child: PinCreationView(
          title: ParentLockTexts.newPinTitle,
          hint: ParentLockTexts.newPinHint,
          onCreated: _onNewPin,
        ),
      ),
    );
  }
}
