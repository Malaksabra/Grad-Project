import 'package:flutter/material.dart';

import '../../child_profile/character/child_friend.dart';
import '../../child_profile/character/child_pose.dart';
import '../../Home/home_style.dart';
import '../follow_up_style.dart';
import '../logic/home_questionnaires.dart';
import '../models/session_evaluation.dart';
import '../questionnaire_texts.dart';
import 'home_questionnaire_screen.dart';

/// Shown once on the first launch, after the questions about the child. It
/// invites the parents to answer the questionnaire before the child starts,
/// but never forces them: [onDone] runs whatever they choose.
class QuestionnaireInviteScreen extends StatefulWidget {
  const QuestionnaireInviteScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<QuestionnaireInviteScreen> createState() =>
      _QuestionnaireInviteScreenState();
}

class _QuestionnaireInviteScreenState extends State<QuestionnaireInviteScreen> {
  final HomeQuestionnaires _saved = HomeQuestionnaires.instance;

  @override
  void initState() {
    super.initState();
    _saved.load();
  }

  Future<void> _start() async {
    final month = _saved.monthToAnswer(dateOnly(DateTime.now()));
    if (month != null) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => HomeQuestionnaireScreen(month: month),
        ),
      );
    }
    if (mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: HomeStyle.screenBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: ChildFriend(height: 170, pose: ChildPose.waving),
                ),
                const SizedBox(height: 20),
                Text(
                  QuestionnaireTexts.inviteTitle.current,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineMedium?.copyWith(
                    fontFamily: HomeStyle.headingFont,
                    fontWeight: FontWeight.w700,
                    color: FollowUpStyle.card.title,
                  ),
                ),
                const SizedBox(height: FollowUpStyle.spacing),
                Text(
                  QuestionnaireTexts.inviteBody.current,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge?.copyWith(
                    fontFamily: HomeStyle.bodyFont,
                    color: HomeStyle.primaryText,
                  ),
                ),
                const SizedBox(height: 28),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: FollowUpStyle.card.accent,
                    minimumSize: const Size.fromHeight(
                      FollowUpStyle.minButtonHeight,
                    ),
                  ),
                  onPressed: _start,
                  child: const Text(QuestionnaireTexts.inviteStart),
                ),
                const SizedBox(height: FollowUpStyle.spacing),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: FollowUpStyle.card.title,
                    minimumSize: const Size.fromHeight(
                      FollowUpStyle.minButtonHeight,
                    ),
                  ),
                  onPressed: widget.onDone,
                  child: const Text(QuestionnaireTexts.inviteLater),
                ),
                const SizedBox(height: FollowUpStyle.spacing),
                Text(
                  QuestionnaireTexts.inviteWhere,
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: FollowUpStyle.mutedText,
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
