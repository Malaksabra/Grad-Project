import 'package:flutter/material.dart';

import '../../Home/home_style.dart';
import '../follow_up_style.dart';
import '../follow_up_texts.dart';
import '../logic/session_evaluations.dart';
import '../models/session_evaluation.dart';
import 'session_evaluation_screen.dart';

/// The page behind the "تقييم طفلي" card: therapy sessions and the monthly
/// report. There are no session appointments here; the mother only records
/// an evaluation after a session happens.
class ChildFollowUpScreen extends StatelessWidget {
  const ChildFollowUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeStyle.screenBackground,
      appBar: AppBar(
        backgroundColor: HomeStyle.appBarBackground,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(
          FollowUpTexts.pageTitle,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontFamily: HomeStyle.headingFont,
            fontWeight: FontWeight.w700,
            color: HomeStyle.primaryText,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(HomeStyle.screenPadding),
        children: const [
          _SessionsPanel(),
          SizedBox(height: HomeStyle.cardSpacing),
          _ReportPanel(),
        ],
      ),
    );
  }
}

class _SessionsPanel extends StatelessWidget {
  const _SessionsPanel();

  void _openForm(BuildContext context, [SessionEvaluation? evaluation]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SessionEvaluationScreen(evaluation: evaluation),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sessions = SessionEvaluations.instance;

    return _Panel(
      icon: Icons.event_note_rounded,
      title: FollowUpTexts.sessionsTitle,
      child: ListenableBuilder(
        listenable: sessions,
        builder: (context, _) {
          final evaluations = sessions.evaluations;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _MutedText(
                FollowUpTexts.lastSessionLine(
                  sessions.lastSession?.date,
                  dateOnly(DateTime.now()),
                ),
              ),
              const SizedBox(height: FollowUpStyle.spacing),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: FollowUpStyle.card.accent,
                  minimumSize: const Size.fromHeight(
                    FollowUpStyle.minButtonHeight,
                  ),
                ),
                onPressed: () => _openForm(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text(FollowUpTexts.addEvaluation),
              ),
              if (evaluations.isNotEmpty) ...[
                const SizedBox(height: FollowUpStyle.padding),
                Text(
                  FollowUpTexts.previousSessions,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: HomeStyle.primaryText,
                  ),
                ),
                for (final evaluation in evaluations)
                  _EvaluationTile(
                    evaluation: evaluation,
                    onTap: () => _openForm(context, evaluation),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _EvaluationTile extends StatelessWidget {
  const _EvaluationTile({required this.evaluation, required this.onTap});

  final SessionEvaluation evaluation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = MaterialLocalizations.of(
      context,
    ).formatFullDate(evaluation.date);

    return Column(
      children: [
        const Divider(color: FollowUpStyle.divider),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(FollowUpStyle.radius / 2),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        date,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: HomeStyle.primaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      for (final entry in evaluation.ratings.entries)
                        _RatingLine(skill: entry.key, rating: entry.value),
                    ],
                  ),
                ),
                const Icon(Icons.edit_outlined, color: FollowUpStyle.mutedText),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RatingLine extends StatelessWidget {
  const _RatingLine({required this.skill, required this.rating});

  final SessionSkill skill;
  final SkillRating rating;

  @override
  Widget build(BuildContext context) {
    final color = FollowUpStyle.ratingColor(rating);
    return Row(
      children: [
        Icon(FollowUpStyle.ratingIcon(rating), size: 18, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            '${skill.label}: ${rating.label}',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: HomeStyle.primaryText),
          ),
        ),
      ],
    );
  }
}

// The report is not generated yet, so this panel only explains what will
// appear here later.
class _ReportPanel extends StatelessWidget {
  const _ReportPanel();

  @override
  Widget build(BuildContext context) {
    return const _Panel(
      icon: Icons.bar_chart_rounded,
      title: FollowUpTexts.reportTitle,
      child: _MutedText(FollowUpTexts.reportComingSoon),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.icon, required this.title, required this.child});

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(FollowUpStyle.padding),
      decoration: BoxDecoration(
        color: FollowUpStyle.sheetBackground,
        borderRadius: BorderRadius.circular(FollowUpStyle.radius),
        border: Border.all(color: FollowUpStyle.card.background, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: FollowUpStyle.card.accent, size: 28),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontFamily: HomeStyle.headingFont,
                    fontWeight: FontWeight.w700,
                    color: FollowUpStyle.card.title,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: FollowUpStyle.spacing),
          child,
        ],
      ),
    );
  }
}

class _MutedText extends StatelessWidget {
  const _MutedText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(color: FollowUpStyle.mutedText),
    );
  }
}
