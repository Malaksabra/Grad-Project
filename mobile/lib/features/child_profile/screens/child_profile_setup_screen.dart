import 'package:flutter/material.dart';

import '../../Home/home_style.dart';
import '../child_profile_texts.dart';
import '../data/child_profile_storage.dart';
import '../models/child_profile.dart';

/// Asked once, on the first launch: the child's gender (required), then the
/// name (optional). [onDone] runs after the answers are saved.
///
/// With [initialProfile] it edits saved answers instead, from the parents'
/// settings: the answers start filled in and there is a back arrow.
class ChildProfileSetupScreen extends StatefulWidget {
  const ChildProfileSetupScreen({
    super.key,
    required this.storage,
    required this.onDone,
    this.initialProfile,
  });

  final ChildProfileStorage storage;
  final ValueChanged<ChildProfile> onDone;
  final ChildProfile? initialProfile;

  bool get isEditing => initialProfile != null;

  @override
  State<ChildProfileSetupScreen> createState() =>
      _ChildProfileSetupScreenState();
}

class _ChildProfileSetupScreenState extends State<ChildProfileSetupScreen> {
  static const int _stepCount = 2;
  static const int _maxNameLength = 20;
  static const Duration _switchDuration = Duration(milliseconds: 300);

  final TextEditingController _name = TextEditingController();
  ChildGender? _gender;
  bool _isOnNameStep = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _gender = widget.initialProfile?.gender;
    _name.text = widget.initialProfile?.name ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _pickGender(ChildGender gender) {
    setState(() {
      _gender = gender;
      _isOnNameStep = true;
    });
  }

  Future<void> _finish({required bool withName}) async {
    final gender = _gender;
    if (gender == null || _isSaving) return;
    setState(() => _isSaving = true);

    final typed = _name.text.trim();
    final profile = ChildProfile(
      gender: gender,
      name: withName && typed.isNotEmpty ? typed : null,
    );
    await widget.storage.write(profile);
    widget.onDone(profile);
  }

  @override
  Widget build(BuildContext context) {
    final step = _isOnNameStep ? 2 : 1;

    return Scaffold(
      backgroundColor: HomeStyle.screenBackground,
      appBar: widget.isEditing
          ? AppBar(
              title: const Text(ChildProfileTexts.editTitle),
              centerTitle: true,
              backgroundColor: HomeStyle.screenBackground,
              foregroundColor: HomeStyle.primaryText,
            )
          : null,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            _StepBar(step: step, total: _stepCount),
            const SizedBox(height: 24),
            Center(
              child: Image.asset(HomeAssets.bear, width: 110, height: 110),
            ),
            const SizedBox(height: 8),
            if (!widget.isEditing)
              Text(
                ChildProfileTexts.welcome,
                textAlign: TextAlign.center,
                style: _bodyStyle(context, color: HomeStyle.welcomeAccent),
              ),
            const SizedBox(height: 20),
            AnimatedSwitcher(
              duration: _switchDuration,
              child: _isOnNameStep ? _nameStep(context) : _genderStep(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _genderStep(BuildContext context) {
    return Column(
      key: const ValueKey('gender'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(ChildProfileTexts.genderQuestion),
        const SizedBox(height: 6),
        Text(
          ChildProfileTexts.genderHint,
          textAlign: TextAlign.center,
          style: _bodyStyle(context),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _GenderCard(
                emoji: '👦',
                label: ChildProfileTexts.boy,
                colors: HomeStyle.communication,
                isSelected: _gender == ChildGender.boy,
                onTap: () => _pickGender(ChildGender.boy),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _GenderCard(
                emoji: '👧',
                label: ChildProfileTexts.girl,
                colors: HomeStyle.socialSituations,
                isSelected: _gender == ChildGender.girl,
                onTap: () => _pickGender(ChildGender.girl),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: HomeStyle.welcomeGradientStart,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              const Icon(Icons.cake_outlined, color: HomeStyle.welcomeAccent),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  ChildProfileTexts.ageNote,
                  style: _bodyStyle(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _nameStep(BuildContext context) {
    return Column(
      key: const ValueKey('name'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Flexible(child: _Heading(ChildProfileTexts.nameQuestion)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                color: HomeStyle.badgeBorder,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                ChildProfileTexts.optional,
                style: _bodyStyle(context).copyWith(fontSize: 13),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _name,
          maxLength: _maxNameLength,
          textAlign: TextAlign.center,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _finish(withName: true),
          style: const TextStyle(
            fontFamily: HomeStyle.bodyFont,
            fontSize: 20,
            color: HomeStyle.primaryText,
          ),
          decoration: InputDecoration(
            hintText: ChildProfileTexts.nameHint,
            counterText: '',
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 18),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: const BorderSide(
                color: HomeStyle.badgeBorder,
                width: 2,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: const BorderSide(
                color: HomeStyle.badgeBorder,
                width: 2,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(
                color: HomeStyle.communication.accent,
                width: 2,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 56,
          child: FilledButton(
            onPressed: _isSaving ? null : () => _finish(withName: true),
            style: FilledButton.styleFrom(
              backgroundColor: HomeStyle.dailyRoutine.accent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Text(
              widget.isEditing
                  ? ChildProfileTexts.save
                  : ChildProfileTexts.start,
              style: const TextStyle(
                fontFamily: HomeStyle.headingFont,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton.icon(
              onPressed: _isSaving
                  ? null
                  : () => setState(() => _isOnNameStep = false),
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text(ChildProfileTexts.back),
            ),
            // When editing, clearing the box removes the name instead.
            if (!widget.isEditing)
              TextButton(
                onPressed: _isSaving ? null : () => _finish(withName: false),
                child: const Text(ChildProfileTexts.skip),
              ),
          ],
        ),
      ],
    );
  }

  TextStyle _bodyStyle(BuildContext context, {Color? color}) {
    return TextStyle(
      fontFamily: HomeStyle.bodyFont,
      fontSize: 15,
      color: color ?? HomeStyle.primaryText.withValues(alpha: 0.75),
    );
  }
}

/// The two halves of the progress bar: the first fills on the first
/// question, the second on the name.
class _StepBar extends StatelessWidget {
  const _StepBar({required this.step, required this.total});

  final int step;
  final int total;

  static const double _height = 12;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ChildProfileTexts.step(number: step, total: total),
          style: const TextStyle(
            fontFamily: HomeStyle.bodyFont,
            fontSize: 14,
            color: HomeStyle.primaryText,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var index = 1; index <= total; index++) ...[
              if (index > 1) const SizedBox(width: 6),
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  height: _height,
                  decoration: BoxDecoration(
                    color: index <= step
                        ? HomeStyle.dailyRoutine.accent
                        : HomeStyle.badgeBorder,
                    borderRadius: BorderRadius.circular(_height),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontFamily: HomeStyle.headingFont,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: HomeStyle.primaryText,
      ),
    );
  }
}

class _GenderCard extends StatelessWidget {
  const _GenderCard({
    required this.emoji,
    required this.label,
    required this.colors,
    required this.isSelected,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final HomeSectionColors colors;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: Material(
        color: colors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HomeStyle.cardRadius),
          side: BorderSide(
            color: isSelected ? colors.accent : Colors.transparent,
            width: 3,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(HomeStyle.cardRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                Container(
                  width: 84,
                  height: 84,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: HomeStyle.iconCircle,
                    shape: BoxShape.circle,
                  ),
                  child: Text(emoji, style: const TextStyle(fontSize: 48)),
                ),
                const SizedBox(height: 12),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: HomeStyle.headingFont,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: colors.title,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
