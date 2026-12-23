import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../Home/home_style.dart';
import '../follow_up_style.dart';
import '../logic/home_questionnaires.dart';
import '../logic/questionnaire_draft.dart';
import '../models/home_questionnaire.dart';
import '../questionnaire_texts.dart';
import '../widgets/questionnaire_pages.dart';

/// The parents' monthly questions: one short page for each skill, then a
/// last page. Closing it before the end saves nothing.
class HomeQuestionnaireScreen extends StatefulWidget {
  /// A new questionnaire about [month].
  const HomeQuestionnaireScreen({super.key, required DateTime this.month})
    : questionnaire = null;

  /// Changes the answers of [questionnaire].
  const HomeQuestionnaireScreen.edit({
    super.key,
    required HomeQuestionnaire this.questionnaire,
  }) : month = null;

  final DateTime? month;
  final HomeQuestionnaire? questionnaire;

  @override
  State<HomeQuestionnaireScreen> createState() =>
      _HomeQuestionnaireScreenState();
}

class _HomeQuestionnaireScreenState extends State<HomeQuestionnaireScreen> {
  // One page for each skill, and the last one.
  static final int _pageCount = HomeSkill.values.length + 1;

  late final QuestionnaireDraft _draft;
  late final TextEditingController _note;
  final ScrollController _scroll = ScrollController();
  int _page = 0;
  bool _hasChanges = false;
  bool _isSaving = false;

  bool get _isLastPage => _page == _pageCount - 1;

  bool get _canContinue => _isLastPage
      ? _draft.isDone && !_isSaving
      : _draft.isSkillDone(HomeSkill.values[_page]);

  @override
  void initState() {
    super.initState();
    final questionnaire = widget.questionnaire;
    final isStartingPoint = HomeQuestionnaires.instance.isStartingPoint(
      questionnaire,
    );
    _draft = questionnaire == null
        ? QuestionnaireDraft.start(
            month: widget.month!,
            isStartingPoint: isStartingPoint,
          )
        : QuestionnaireDraft.edit(
            questionnaire,
            isStartingPoint: isStartingPoint,
          );
    _note = TextEditingController(text: _draft.note);
  }

  @override
  void dispose() {
    _note.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _change(VoidCallback update) {
    setState(() {
      update();
      _hasChanges = true;
    });
  }

  void _goTo(int page) {
    FocusScope.of(context).unfocus();
    setState(() => _page = page);
    _scroll.jumpTo(0);
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    _draft.note = _note.text;
    await HomeQuestionnaires.instance.save(_draft.build(DateTime.now()));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text(QuestionnaireTexts.saved)));
    Navigator.of(context).pop();
  }

  Future<void> _askToLeave() async {
    final isLeaving = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: const Text(QuestionnaireTexts.leaveQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(QuestionnaireTexts.leave),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(QuestionnaireTexts.stay),
          ),
        ],
      ),
    );
    if (isLeaving == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _askToLeave();
      },
      child: Scaffold(
        backgroundColor: HomeStyle.screenBackground,
        appBar: AppBar(
          backgroundColor: HomeStyle.appBarBackground,
          scrolledUnderElevation: 0,
          title: Text(
            _draft.isStartingPoint
                ? QuestionnaireTexts.startingPoint
                : QuestionnaireTexts.formTitle,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontFamily: HomeStyle.headingFont,
              fontWeight: FontWeight.w700,
              color: HomeStyle.primaryText,
            ),
          ),
        ),
        body: SafeArea(
          // Not a lazy list: every question stays in reach of a screen reader.
          child: SingleChildScrollView(
            controller: _scroll,
            padding: const EdgeInsets.all(HomeStyle.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _PageProgress(number: _page + 1, total: _pageCount),
                const SizedBox(height: FollowUpStyle.padding),
                if (_isLastPage)
                  QuestionnaireLastPage(
                    draft: _draft,
                    note: _note,
                    onFavorite: (activity) =>
                        _change(() => _draft.favorite = activity),
                    onFocus: (skill) => _change(() => _draft.nextFocus = skill),
                    onNote: (note) => _change(() => _draft.note = note),
                  )
                else
                  QuestionnaireSkillPage(
                    skill: HomeSkill.values[_page],
                    draft: _draft,
                    onAnswer: (question, level) =>
                        _change(() => _draft.answers[question] = level),
                    onChange: (skill, change) =>
                        _change(() => _draft.changes[skill] = change),
                  ),
                const SizedBox(height: FollowUpStyle.spacing),
                _PageButtons(
                  isLastPage: _isLastPage,
                  onBack: _page == 0 ? null : () => _goTo(_page - 1),
                  onNext: !_canContinue
                      ? null
                      : _isLastPage
                      ? _save
                      : () => _goTo(_page + 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PageProgress extends StatelessWidget {
  const _PageProgress({required this.number, required this.total});

  final int number;
  final int total;

  static const double _height = 10;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          // The text next to it says the same.
          child: ExcludeSemantics(
            child: LinearProgressIndicator(
              value: number / total,
              minHeight: _height,
              borderRadius: BorderRadius.circular(_height / 2),
              color: FollowUpStyle.card.accent,
              backgroundColor: AppColors.track,
            ),
          ),
        ),
        const SizedBox(width: FollowUpStyle.spacing),
        Text(
          QuestionnaireTexts.step(number: number, total: total),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: FollowUpStyle.card.title,
          ),
        ),
      ],
    );
  }
}

class _PageButtons extends StatelessWidget {
  const _PageButtons({
    required this.isLastPage,
    required this.onBack,
    required this.onNext,
  });

  final bool isLastPage;

  /// Null on the first page, where there is nothing before it.
  final VoidCallback? onBack;

  /// Null until the page is answered.
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    const size = Size.fromHeight(FollowUpStyle.minButtonHeight);
    return Row(
      children: [
        if (onBack != null) ...[
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: size,
                foregroundColor: FollowUpStyle.card.title,
              ),
              onPressed: onBack,
              child: const Text(QuestionnaireTexts.back),
            ),
          ),
          const SizedBox(width: FollowUpStyle.spacing),
        ],
        Expanded(
          flex: 2,
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: size,
              backgroundColor: FollowUpStyle.card.accent,
            ),
            onPressed: onNext,
            child: Text(
              isLastPage ? QuestionnaireTexts.save : QuestionnaireTexts.next,
            ),
          ),
        ),
      ],
    );
  }
}
