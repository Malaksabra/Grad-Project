import 'package:flutter/material.dart';

import '../notification_texts.dart';
import '../parent_notifications.dart';

/// The switch in the parents' settings that turns all the notifications on
/// or off (13.3).
class NotificationsSettingsTile extends StatelessWidget {
  const NotificationsSettingsTile({super.key, this.notifications});

  /// Leave empty for the app's one. Tests pass their own.
  final ParentNotifications? notifications;

  Future<void> _onChanged(
    BuildContext context,
    ParentNotifications notifications,
    bool isOn,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final isAllowed = await notifications.setEnabled(isOn);
    if (!isAllowed) {
      messenger.showSnackBar(
        const SnackBar(content: Text(NotificationTexts.permissionDenied)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifications = this.notifications ?? ParentNotifications.instance;
    return ListenableBuilder(
      listenable: notifications,
      builder: (context, _) {
        final isOn = notifications.isEnabled;
        return SwitchListTile(
          secondary: Icon(
            isOn
                ? Icons.notifications_active_rounded
                : Icons.notifications_off_rounded,
          ),
          title: const Text(NotificationTexts.switchTitle),
          subtitle: Text(
            isOn ? NotificationTexts.switchOn : NotificationTexts.switchOff,
          ),
          value: isOn,
          onChanged: (value) => _onChanged(context, notifications, value),
        );
      },
    );
  }
}
