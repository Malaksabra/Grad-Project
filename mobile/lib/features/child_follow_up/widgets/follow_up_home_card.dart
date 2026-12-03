import 'package:flutter/material.dart';

import '../../Home/home_style.dart';
import '../follow_up_style.dart';
import '../follow_up_texts.dart';
import '../logic/session_evaluations.dart';
import '../models/session_evaluation.dart';
import '../screens/child_follow_up_screen.dart';

/// The "تقييم طفلي" card on the parent Home screen. It shows when the last
/// session was and opens the follow-up page.
class FollowUpHomeCard extends StatefulWidget {
  const FollowUpHomeCard({super.key});

  @override
  State<FollowUpHomeCard> createState() => _FollowUpHomeCardState();
}

class _FollowUpHomeCardState extends State<FollowUpHomeCard> {
  final SessionEvaluations _sessions = SessionEvaluations.instance;

  @override
  void initState() {
    super.initState();
    _sessions.load();
  }

  void _openFollowUp() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ChildFollowUpScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    const colors = FollowUpStyle.card;
    final textTheme = Theme.of(context).textTheme;
    final borderRadius = BorderRadius.circular(HomeStyle.cardRadius);

    return Container(
      padding: const EdgeInsets.only(bottom: HomeStyle.cardDepth),
      decoration: BoxDecoration(
        color: colors.accent,
        borderRadius: borderRadius,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            color: colors.background,
            borderRadius: borderRadius,
          ),
          child: InkWell(
            onTap: _openFollowUp,
            child: Padding(
              padding: const EdgeInsets.all(FollowUpStyle.padding),
              child: Row(
                children: [
                  const _CardIcon(),
                  const SizedBox(width: FollowUpStyle.padding),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          FollowUpTexts.cardTitle,
                          style: textTheme.headlineSmall?.copyWith(
                            fontFamily: HomeStyle.headingFont,
                            fontWeight: FontWeight.w700,
                            color: colors.title,
                          ),
                        ),
                        Text(
                          FollowUpTexts.cardDescription,
                          style: textTheme.bodyMedium?.copyWith(
                            fontFamily: HomeStyle.bodyFont,
                            color: colors.title,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ListenableBuilder(
                          listenable: _sessions,
                          builder: (context, _) => Text(
                            FollowUpTexts.lastSessionLine(
                              _sessions.lastSession?.date,
                              dateOnly(DateTime.now()),
                            ),
                            style: textTheme.bodyMedium?.copyWith(
                              fontFamily: HomeStyle.bodyFont,
                              fontWeight: FontWeight.w600,
                              color: colors.title,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_left, color: colors.title, size: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardIcon extends StatelessWidget {
  const _CardIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: HomeStyle.iconCircleSize,
      height: HomeStyle.iconCircleSize,
      decoration: const BoxDecoration(
        color: HomeStyle.iconCircle,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.assignment_outlined,
        size: HomeStyle.iconSize,
        color: FollowUpStyle.card.accent,
      ),
    );
  }
}
