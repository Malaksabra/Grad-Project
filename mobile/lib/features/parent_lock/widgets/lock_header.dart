import 'package:flutter/material.dart';

import '../parent_lock_style.dart';

/// The icon, title and short explanation at the top of a lock page.
class LockHeader extends StatelessWidget {
  const LockHeader({
    super.key,
    required this.icon,
    required this.title,
    this.body,
  });

  final IconData icon;
  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final body = this.body;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: ParentLockStyle.headerIconSize,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: ParentLockStyle.gap),
        Text(
          title,
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        if (body != null) ...[
          const SizedBox(height: ParentLockStyle.smallGap),
          Text(
            body,
            style: theme.textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

/// A red line under the header, or nothing when [message] is null.
class ErrorLine extends StatelessWidget {
  const ErrorLine({super.key, required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    if (message == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: ParentLockStyle.gap),
      child: Text(
        message,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: theme.colorScheme.error,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

/// Centers a lock page's content, scrolls on small screens and keeps it
/// narrow on tablets.
class LockPageBody extends StatelessWidget {
  const LockPageBody({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(ParentLockStyle.screenPadding),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ParentLockStyle.maxContentWidth,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
