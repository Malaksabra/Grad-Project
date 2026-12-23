import 'package:flutter/material.dart';

import '../../../shared/widgets/parent_card.dart';
import '../../Home/home_style.dart';
import '../../parent_lock/parent_lock.dart';
import '../follow_up_style.dart';
import '../follow_up_texts.dart';
import '../logic/session_evaluations.dart';
import '../models/session_evaluation.dart';

/// The form the specialist (or the mother) fills in after a session. Every
/// answer is a choice, so it takes less than a minute; only the note is text.
///
/// The session date is today by default, because the form is meant to be
/// filled right after the session. It can be changed if it is filled later.
///
/// The parent hands the phone to the specialist to fill a new evaluation, so
/// saving or closing it asks for the parents' lock before their area shows
/// again (requirement 12.2). Only the parents open an old one to edit it, so
/// closing that one does not ask.
class SessionEvaluationScreen extends StatefulWidget {
  const SessionEvaluationScreen({super.key, this.evaluation});

  /// The evaluation to edit, or null for a new one.
  final SessionEvaluation? evaluation;

  @override
  State<SessionEvaluationScreen> createState() =>
      _SessionEvaluationScreenState();
}

class _SessionEvaluationScreenState extends State<SessionEvaluationScreen> {
  static const int _noteMaxLength = 200;

  // How far back a session date can go when the form is filled late.
  static const Duration _oldestSessionDate = Duration(days: 365);

  late DateTime _date;
  final Map<SessionSkill, SkillRating?> _ratings = {};
  ChildCooperation? _cooperation;
  final Set<SessionSkill> _homeFocus = {};
  late final TextEditingController _note;

  bool _isClosing = false;

  bool get _isEditing => widget.evaluation != null;

  // Every chosen skill needs a rating before saving.
  bool get _canSave =>
      _ratings.isNotEmpty && _ratings.values.every((rating) => rating != null);

  @override
  void initState() {
    super.initState();
    final evaluation = widget.evaluation;
    _date = evaluation?.date ?? dateOnly(DateTime.now());
    _ratings.addAll(evaluation?.ratings ?? {});
    _cooperation = evaluation?.cooperation;
    _homeFocus.addAll(evaluation?.homeFocus ?? {});
    _note = TextEditingController(text: evaluation?.note ?? '');
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = dateOnly(DateTime.now());
    final oldest = today.subtract(_oldestSessionDate);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: _date.isBefore(oldest) ? _date : oldest,
      lastDate: today,
    );
    if (picked != null) setState(() => _date = dateOnly(picked));
  }

  void _toggleSkill(SessionSkill skill, bool isChosen) {
    setState(() {
      if (isChosen) {
        _ratings[skill] = null;
      } else {
        _ratings.remove(skill);
      }
    });
  }

  // The lock page takes the place of the form, so nothing of the parents'
  // area shows in between.
  void _close() {
    if (_isEditing) {
      Navigator.of(context).pop();
      return;
    }
    if (_isClosing) return;
    _isClosing = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const ParentRelockScreen()),
    );
  }

  Future<void> _save() async {
    final evaluation = SessionEvaluation(
      id:
          widget.evaluation?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      date: _date,
      ratings: {
        for (final skill in SessionSkill.values)
          if (_ratings[skill] case final rating?) skill: rating,
      },
      cooperation: _cooperation,
      homeFocus: {..._homeFocus},
      note: _note.text.trim(),
    );
    await SessionEvaluations.instance.save(evaluation);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text(FollowUpTexts.saved)));
    _close();
  }

  Future<void> _delete() async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: const Text(FollowUpTexts.deleteQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(FollowUpTexts.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(FollowUpTexts.confirmDelete),
          ),
        ],
      ),
    );
    if (isConfirmed != true) return;
    await SessionEvaluations.instance.delete(widget.evaluation!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Both the back arrow and the phone's back button go through the lock.
      canPop: _isEditing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: _buildForm(context),
    );
  }

  Widget _buildForm(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeStyle.screenBackground,
      appBar: AppBar(
        backgroundColor: HomeStyle.appBarBackground,
        scrolledUnderElevation: 0,
        title: Text(
          _isEditing ? FollowUpTexts.editFormTitle : FollowUpTexts.formTitle,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontFamily: HomeStyle.headingFont,
            fontWeight: FontWeight.w700,
            color: HomeStyle.primaryText,
          ),
        ),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: FollowUpTexts.delete,
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(HomeStyle.screenPadding),
        children: [
          _DateSection(date: _date, onChange: _pickDate),
          _FormSection(
            title: FollowUpTexts.skillsQuestion,
            hint: FollowUpTexts.skillsHint,
            child: Column(
              children: [
                for (final skill in SessionSkill.values)
                  _SkillRatingRow(
                    skill: skill,
                    isChosen: _ratings.containsKey(skill),
                    rating: _ratings[skill],
                    onChosenChanged: (isChosen) =>
                        _toggleSkill(skill, isChosen),
                    onRated: (rating) =>
                        setState(() => _ratings[skill] = rating),
                  ),
              ],
            ),
          ),
          _FormSection(
            title: FollowUpTexts.cooperationQuestion,
            isOptional: true,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in ChildCooperation.values)
                  ChoiceChip(
                    label: Text(option.label),
                    selected: _cooperation == option,
                    // Tapping the chosen option again clears it.
                    onSelected: (isSelected) => setState(
                      () => _cooperation = isSelected ? option : null,
                    ),
                  ),
              ],
            ),
          ),
          _FormSection(
            title: FollowUpTexts.homeFocusQuestion,
            isOptional: true,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final skill in SessionSkill.values)
                  FilterChip(
                    label: Text(skill.label),
                    selected: _homeFocus.contains(skill),
                    onSelected: (isSelected) => setState(
                      () => isSelected
                          ? _homeFocus.add(skill)
                          : _homeFocus.remove(skill),
                    ),
                  ),
              ],
            ),
          ),
          _FormSection(
            title: FollowUpTexts.noteQuestion,
            isOptional: true,
            child: TextField(
              controller: _note,
              maxLength: _noteMaxLength,
              maxLines: 3,
              decoration: const InputDecoration(
                filled: true,
                fillColor: FollowUpStyle.sheetBackground,
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(height: FollowUpStyle.spacing),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: FollowUpStyle.card.accent,
              minimumSize: const Size.fromHeight(FollowUpStyle.minButtonHeight),
            ),
            onPressed: _canSave ? _save : null,
            child: const Text(FollowUpTexts.save),
          ),
        ],
      ),
    );
  }
}

class _DateSection extends StatelessWidget {
  const _DateSection({required this.date, required this.onChange});

  final DateTime date;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final isToday = date == dateOnly(DateTime.now());
    final formatted = MaterialLocalizations.of(context).formatFullDate(date);

    return _FormSection(
      title: FollowUpTexts.sessionDate,
      child: Row(
        children: [
          const Icon(
            Icons.calendar_today_rounded,
            color: HomeStyle.primaryText,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isToday ? '${FollowUpTexts.today} - $formatted' : formatted,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: HomeStyle.primaryText),
            ),
          ),
          TextButton(
            onPressed: onChange,
            child: const Text(FollowUpTexts.changeDate),
          ),
        ],
      ),
    );
  }
}

class _SkillRatingRow extends StatelessWidget {
  const _SkillRatingRow({
    required this.skill,
    required this.isChosen,
    required this.rating,
    required this.onChosenChanged,
    required this.onRated,
  });

  final SessionSkill skill;
  final bool isChosen;
  final SkillRating? rating;
  final ValueChanged<bool> onChosenChanged;
  final ValueChanged<SkillRating> onRated;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(skill.label),
          value: isChosen,
          onChanged: (value) => onChosenChanged(value ?? false),
        ),
        if (isChosen)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 40, bottom: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in SkillRating.values)
                  ChoiceChip(
                    avatar: Icon(
                      FollowUpStyle.ratingIcon(option),
                      color: FollowUpStyle.ratingColor(option),
                      size: 18,
                    ),
                    label: Text(option.label),
                    selected: rating == option,
                    onSelected: (_) => onRated(option),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _FormSection extends StatelessWidget {
  const _FormSection({
    required this.title,
    required this.child,
    this.hint,
    this.isOptional = false,
  });

  final String title;
  final String? hint;
  final bool isOptional;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: FollowUpStyle.spacing),
      // A Material, so the touch effect of the skill rows shows on it.
      child: ParentCard(
        padding: const EdgeInsets.all(FollowUpStyle.padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isOptional ? '$title ${FollowUpTexts.optional}' : title,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: HomeStyle.primaryText,
              ),
            ),
            if (hint case final hint?)
              Text(
                hint,
                style: textTheme.bodySmall?.copyWith(
                  color: FollowUpStyle.mutedText,
                ),
              ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}
