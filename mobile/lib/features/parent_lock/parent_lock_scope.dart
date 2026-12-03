import 'package:flutter/widgets.dart';

import 'logic/parent_lock_controller.dart';
import 'parent_lock_services.dart';

/// Gives every screen of the app access to the parents' lock.
///
/// It sits above MaterialApp, so pages opened with Navigator can reach it.
class ParentLockScope extends StatefulWidget {
  const ParentLockScope({super.key, required this.child, this.services});

  final Widget child;

  /// Leave empty to use the phone. Tests pass fakes here.
  final ParentLockServices? services;

  static ParentLockServices servicesOf(BuildContext context) =>
      _inherited(context, listen: false).services;

  /// The lock, rebuilding [context] when its state changes.
  static ParentLockController controllerOf(BuildContext context) =>
      _inherited(context, listen: true).services.controller;

  static _ParentLockInherited _inherited(
    BuildContext context, {
    required bool listen,
  }) {
    final inherited = listen
        ? context.dependOnInheritedWidgetOfExactType<_ParentLockInherited>()
        : context.getInheritedWidgetOfExactType<_ParentLockInherited>();
    assert(inherited != null, 'No ParentLockScope above this widget.');
    return inherited!;
  }

  @override
  State<ParentLockScope> createState() => _ParentLockScopeState();
}

class _ParentLockScopeState extends State<ParentLockScope> {
  late final ParentLockServices _services;

  @override
  void initState() {
    super.initState();
    _services = widget.services ?? ParentLockServices.device();
    _services.start();
  }

  @override
  void dispose() {
    _services.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ParentLockInherited(services: _services, child: widget.child);
  }
}

class _ParentLockInherited extends InheritedNotifier<ParentLockController> {
  _ParentLockInherited({required this.services, required super.child})
    : super(notifier: services.controller);

  final ParentLockServices services;
}
