import 'package:flutter/material.dart';

import '../../../core/theme/section_colors.dart';
import '../../Home/home_style.dart';
import '../games_texts.dart';
import '../logic/games_settings.dart';
import '../models/game_kind.dart';
import '../models/game_level.dart';

/// The games card on the parent's Home page (requirements 1.3 and 10.5):
/// this week's games with their levels, today's play time left, and next
/// week's game. If the parent has not chosen next week's game yet, it shows
/// a reminder with the game that will be used on Saturday.
class GamesHomeCard extends StatelessWidget {
  const GamesHomeCard({super.key, required this.settings, this.onTap});

  final GamesSettings settings;

  /// Opens the games section.
  final VoidCallback? onTap;

  static const SectionPalette _colors = SectionColors.play;
  static const Color _reminderBackground = Color(0xFFFFF3E0);
  static const Color _reminderBorder = Color(0xFFE8A04C);
  static const Color _reminderText = Color(0xFF7A4A10);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final borderRadius = BorderRadius.circular(HomeStyle.cardRadius);
    final body = textTheme.bodyMedium?.copyWith(
      fontFamily: HomeStyle.bodyFont,
      fontWeight: FontWeight.w600,
      color: _colors.text,
    );

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final weekly = settings.weeklyGame;
        final extra = settings.extraGame;
        final next = settings.nextWeekGame;
        String withLevel(GameKind game) =>
            '${game.title} (${GamesTexts.levelTitle(settings.levelOf(game))})';

        return Container(
          padding: const EdgeInsets.only(bottom: HomeStyle.cardDepth),
          decoration: BoxDecoration(
            color: _colors.text.withValues(alpha: 0.35),
            borderRadius: borderRadius,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: borderRadius,
            clipBehavior: Clip.antiAlias,
            child: Ink(
              decoration: BoxDecoration(
                color: _colors.background,
                borderRadius: borderRadius,
              ),
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              GamesTexts.homeCardTitle,
                              style: textTheme.headlineSmall?.copyWith(
                                fontFamily: HomeStyle.headingFont,
                                fontWeight: FontWeight.w700,
                                color: _colors.text,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.chevron_left,
                            color: _colors.text,
                            size: 32,
                          ),
                        ],
                      ),
                      Text(
                        GamesTexts.homeWeeklyGame(withLevel(weekly)),
                        style: body,
                      ),
                      if (extra != null)
                        Text(
                          GamesTexts.homeExtraGame(withLevel(extra)),
                          style: body,
                        ),
                      Text(
                        GamesTexts.homeTimeLeft(
                          formatTime(settings.remainingSeconds),
                        ),
                        style: body,
                      ),
                      if (next != null)
                        Text(
                          GamesTexts.homeNextWeekGame(next.title),
                          style: body,
                        )
                      else ...[
                        const SizedBox(height: 10),
                        _Reminder(
                          automaticGame: settings.automaticNextWeekGame.title,
                          onTap: onTap,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// "لسه مختارتوش لعبة الأسبوع الجاي" with the game used on Saturday.
class _Reminder extends StatelessWidget {
  const _Reminder({required this.automaticGame, this.onTap});

  final String automaticGame;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final style = textTheme.bodyMedium?.copyWith(
      fontFamily: HomeStyle.bodyFont,
      color: GamesHomeCard._reminderText,
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: GamesHomeCard._reminderBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: GamesHomeCard._reminderBorder, width: 2),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.notifications_active_rounded,
            color: GamesHomeCard._reminderBorder,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  GamesTexts.homeReminderTitle,
                  style: style?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(GamesTexts.nextWeekAutomatic(automaticGame), style: style),
              ],
            ),
          ),
          if (onTap != null)
            TextButton(
              onPressed: onTap,
              child: Text(
                GamesTexts.homeChooseGame,
                style: style?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
    );
  }
}
