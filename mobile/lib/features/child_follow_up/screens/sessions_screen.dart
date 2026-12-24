import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/parent_card.dart';
import '../../../shared/widgets/section_art.dart';
import '../follow_up_style.dart';
import '../follow_up_texts.dart';
import '../logic/session_evaluations.dart';
import '../models/session_evaluation.dart';
import '../widgets/follow_up_page.dart';
import '../widgets/follow_up_panel.dart';
import 'session_evaluation_screen.dart';

/// The therapy sessions: a button to record an evaluation, then the ones
/// before, from newest to oldest. There are no session appointments here;
/// the mother only records an evaluation after a session happens.
class SessionsScreen extends StatefulWidget {
  const SessionsScreen({super.key});

  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  final SessionEvaluations _sessions = SessionEvaluations.instance;

  @override
  void initState() {
    super.initState();
    _sessions.load();
  }

  void _openForm([SessionEvaluation? evaluation]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SessionEvaluationScreen(evaluation: evaluation),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _sessions,
      builder: (context, _) {
        final evaluations = _sessions.evaluations;
        return FollowUpPage(
          title: FollowUpTexts.sessionsTitle,
          subtitle: FollowUpTexts.lastSessionLine(
            _sessions.lastSession?.date,
            dateOnly(DateTime.now()),
          ),
          art: SectionArtKind.sessions,
          children: [
            FollowUpButton(
              label: FollowUpTexts.addEvaluation,
              icon: Icons.add_rounded,
              onPressed: _openForm,
            ),
            if (evaluations.isEmpty) ...[
              const SizedBox(height: 16),
              const ParentCard(
                child: FollowUpMutedText(FollowUpTexts.sessionsHint),
              ),
            ] else ...[
              const FollowUpHeading(FollowUpTexts.previousSessions),
              for (final evaluation in evaluations)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _EvaluationCard(
                    evaluation: evaluation,
                    onTap: () => _openForm(evaluation),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}

/// One session: its day, then how each skill went.
class _EvaluationCard extends StatelessWidget {
  const _EvaluationCard({required this.evaluation, required this.onTap});

  final SessionEvaluation evaluation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ParentCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  MaterialLocalizations.of(
                    context,
                  ).formatFullDate(evaluation.date),
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ),
              const Icon(
                Icons.edit_outlined,
                size: 20,
                color: AppColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final entry in evaluation.ratings.entries)
            _RatingLine(skill: entry.key, rating: entry.value),
        ],
      ),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(FollowUpStyle.ratingIcon(rating), size: 20, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${skill.label}: ${rating.label}',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.text),
            ),
          ),
        ],
      ),
    );
  }
}
