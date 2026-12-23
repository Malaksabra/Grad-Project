import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/parent_card.dart';
import '../../child_profile/child_profile_texts.dart';
import '../../child_profile/widgets/child_profile_tile.dart';
import '../../notifications/notification_texts.dart';
import '../../notifications/widgets/notifications_settings_tile.dart';

import '../logic/parent_lock_controller.dart';
import '../models/linked_account.dart';
import '../models/unlock_method.dart';
import '../parent_lock_scope.dart';
import '../parent_lock_texts.dart';
import '../require_parent_unlock.dart';
import '../widgets/account_offer_view.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/lock_header.dart';
import 'change_pin_screen.dart';

/// The lock part of the parents' settings: how to unlock, changing the PIN,
/// the optional account and its backup, and deleting all data.
///
/// It belongs inside the parents' area, so open it only after
/// requireParentUnlock returned true.
class ParentSettingsScreen extends StatefulWidget {
  const ParentSettingsScreen({super.key});

  @override
  State<ParentSettingsScreen> createState() => _ParentSettingsScreenState();
}

class _ParentSettingsScreenState extends State<ParentSettingsScreen> {
  late final Future<bool> _hasBiometrics;

  @override
  void initState() {
    super.initState();
    _hasBiometrics = ParentLockScope.servicesOf(
      context,
    ).controller.isBiometricsAvailable();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ParentLockScope.controllerOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text(ParentLockTexts.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const _SettingsGroup(
            title: ChildProfileTexts.section,
            children: [ChildProfileTile()],
          ),
          _SettingsGroup(
            title: ParentLockTexts.unlockSection,
            children: [
              FutureBuilder<bool>(
                future: _hasBiometrics,
                builder: (context, snapshot) => _UnlockMethodTile(
                  controller: controller,
                  hasBiometrics: snapshot.data ?? false,
                ),
              ),
              const _ChangePinTile(),
            ],
          ),
          _SettingsGroup(
            title: ParentLockTexts.accountSection,
            children: [_AccountTile(controller: controller)],
          ),
          const _SettingsGroup(
            title: NotificationTexts.settingsSection,
            children: [NotificationsSettingsTile()],
          ),
          const _SettingsGroup(
            title: ParentLockTexts.dataSection,
            children: [_WipeDataTile()],
          ),
        ],
      ),
    );
  }
}

/// A title, then its rows together on one white card.
class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(title),
        ParentCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 18, 4, 8),
      child: Text(
        text,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
      ),
    );
  }
}

class _UnlockMethodTile extends StatelessWidget {
  const _UnlockMethodTile({
    required this.controller,
    required this.hasBiometrics,
  });

  final ParentLockController controller;
  final bool hasBiometrics;

  Future<void> _onChanged(BuildContext context, bool useBiometrics) async {
    if (useBiometrics) {
      // Any fingerprint or face on the phone opens the parents' area, the
      // child's too, so the parents decide knowing that.
      final isConfirmed = await showConfirmDialog(
        context,
        title: ParentLockTexts.biometricsWarningTitle,
        body: ParentLockTexts.biometricsWarning,
        confirm: ParentLockTexts.turnOn,
      );
      if (!isConfirmed) return;
      await controller.setUnlockMethod(UnlockMethod.biometricsThenPin);
      return;
    }
    // PIN only with no account: there is no way back if the PIN is lost.
    if (!controller.hasLinkedAccount) {
      final isConfirmed = await showConfirmDialog(
        context,
        title: ParentLockTexts.noRecoveryTitle,
        body: ParentLockTexts.noRecoveryBody,
        confirm: ParentLockTexts.continueAction,
      );
      if (!isConfirmed) return;
    }
    await controller.setUnlockMethod(UnlockMethod.pinOnly);
  }

  @override
  Widget build(BuildContext context) {
    if (!hasBiometrics) {
      return const ListTile(
        leading: Icon(Icons.pin_outlined),
        title: Text(ParentLockTexts.noBiometricsOnPhone),
      );
    }
    final isOn = controller.unlockMethod == UnlockMethod.biometricsThenPin;
    return SwitchListTile(
      secondary: const Icon(Icons.fingerprint_rounded),
      title: const Text(ParentLockTexts.biometricsSwitch),
      subtitle: Text(
        isOn
            ? ParentLockTexts.biometricsSwitchOn
            : ParentLockTexts.biometricsSwitchOff,
      ),
      value: isOn,
      onChanged: (value) => _onChanged(context, value),
    );
  }
}

class _ChangePinTile extends StatelessWidget {
  const _ChangePinTile();

  Future<void> _change(BuildContext context) async {
    final controller = ParentLockScope.servicesOf(context).controller;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    // Asked again even though the parents' area is open, so a child who
    // finds it open cannot change the PIN.
    final isAllowed = await controller.allowPinChange(
      confirmIdentity: () => requireParentUnlock(
        context,
        title: ParentLockTexts.changePinConfirmTitle,
        biometricReason: ParentLockTexts.changePinReason,
      ),
    );
    if (!isAllowed) return;
    final isChanged = await navigator.push<bool>(
      MaterialPageRoute(builder: (_) => const ChangePinScreen()),
    );
    if (isChanged ?? false) {
      messenger.showSnackBar(
        const SnackBar(content: Text(ParentLockTexts.pinChanged)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.password_rounded),
      title: const Text(ParentLockTexts.changePin),
      onTap: () => _change(context),
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({required this.controller});

  final ParentLockController controller;

  Future<void> _link(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (pageContext) => Scaffold(
          appBar: AppBar(),
          body: LockPageBody(
            child: AccountOfferView(
              onSignedIn: (LinkedAccount account) async {
                await controller.linkAccount(account);
                if (pageContext.mounted) Navigator.of(pageContext).pop();
              },
              onNotNow: () => Navigator.of(pageContext).pop(),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _unlink(BuildContext context) async {
    final accounts = ParentLockScope.servicesOf(context).accountService;
    final isConfirmed = await showConfirmDialog(
      context,
      title: ParentLockTexts.unlink,
      body: ParentLockTexts.unlinkConfirm,
      confirm: ParentLockTexts.unlink,
    );
    if (!isConfirmed) return;
    await controller.unlinkAccount();
    try {
      await accounts.signOut();
    } on Object {
      // The account is already unlinked; signing out is only tidying up.
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = controller.linkedAccount;
    // The button goes under the text, not beside it: on a small phone or
    // with large text, a button beside it does not fit.
    if (account == null) {
      return _TileWithButton(
        tile: const ListTile(
          leading: Icon(Icons.cloud_off_rounded),
          title: Text(ParentLockTexts.noAccount),
          subtitle: Text(ParentLockTexts.backupOff),
        ),
        button: FilledButton.tonal(
          onPressed: () => _link(context),
          child: const Text(ParentLockTexts.signInWithGoogle),
        ),
      );
    }
    return _TileWithButton(
      tile: ListTile(
        leading: const Icon(Icons.account_circle_rounded),
        title: const Text(ParentLockTexts.linkedAs),
        subtitle: Text(account.email, textDirection: TextDirection.ltr),
      ),
      button: TextButton(
        onPressed: () => _unlink(context),
        child: const Text(ParentLockTexts.unlink),
      ),
    );
  }
}

class _TileWithButton extends StatelessWidget {
  const _TileWithButton({required this.tile, required this.button});

  final Widget tile;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        tile,
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: button,
        ),
      ],
    );
  }
}

class _WipeDataTile extends StatelessWidget {
  const _WipeDataTile();

  Future<void> _wipe(BuildContext context) async {
    final services = ParentLockScope.servicesOf(context);
    final navigator = Navigator.of(context);
    final isConfirmed = await showConfirmDialog(
      context,
      title: ParentLockTexts.wipeData,
      body: ParentLockTexts.wipeConfirmBody,
      confirm: ParentLockTexts.wipe,
      isDestructive: true,
    );
    if (!isConfirmed || !context.mounted) return;

    // Asked again even though the parents' area is open, so a child who
    // finds it open cannot delete everything.
    final isWiped = await services.controller.wipeAllData(
      confirmIdentity: () => requireParentUnlock(
        context,
        title: ParentLockTexts.confirmWipeTitle,
        biometricReason: ParentLockTexts.confirmWipeReason,
      ),
      wiper: services.dataWiper,
    );
    if (!isWiped) return;
    try {
      await services.accountService.signOut();
    } on Object {
      // The data is already gone; signing out is only tidying up.
    }
    // Back to the first page, where the setup now shows.
    navigator.popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(Icons.delete_forever_rounded, color: colors.error),
      title: Text(
        ParentLockTexts.wipeData,
        style: TextStyle(color: colors.error),
      ),
      subtitle: const Text(ParentLockTexts.wipeDataHint),
      onTap: () => _wipe(context),
    );
  }
}
