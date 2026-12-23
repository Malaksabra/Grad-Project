import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/parent_card.dart';
import '../../../shared/widgets/section_art.dart';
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

  static const double _artBox = 84;
  static const Color _reminderBackground = AppColors.rewardSoft;
  static const Color _reminderBorder = AppColors.reward;
  static const Color _reminderText = AppColors.onReward;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final body = textTheme.bodyMedium?.copyWith(
      fontFamily: HomeStyle.bodyFont,
      color: AppColors.mutedText,
    );

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final weekly = settings.weeklyGame;
        final extra = settings.extraGame;
        final next = settings.nextWeekGame;
        String withLevel(GameKind game) =>
            '${game.title} (${GamesTexts.levelTitle(settings.levelOf(game))})';

        return ParentCard(
          onTap: onTap,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const SoftIconBox(
                    size: _artBox,
                    child: SectionArt(SectionArtKind.games, size: _artBox - 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          GamesTexts.homeCardTitle,
                          style: textTheme.titleLarge?.copyWith(
                            fontSize: 19,
                            height: 1.3,
                            color: AppColors.text,
                          ),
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
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_left_rounded,
                    color: AppColors.primary,
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1),
              ),
              _InfoLine(
                icon: Icons.timer_outlined,
                text: GamesTexts.homeTimeLeft(
                  formatTime(settings.remainingSeconds),
                ),
                style: body,
              ),
              if (next != null) ...[
                const SizedBox(height: 8),
                _InfoLine(
                  icon: Icons.event_outlined,
                  text: GamesTexts.homeNextWeekGame(next.title),
                  style: body,
                ),
              ] else ...[
                const SizedBox(height: 12),
                GamesNextWeekReminder(
                  automaticGame: settings.automaticNextWeekGame.title,
                  onTap: onTap,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.icon,
    required this.text,
    required this.style,
  });

  final IconData icon;
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}

/// "لسه مختارتوش لعبة الأسبوع الجاي" with the game used on Saturday.
class GamesNextWeekReminder extends StatelessWidget {
  const GamesNextWeekReminder({
    super.key,
    required this.automaticGame,
    this.onTap,
  });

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
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                      style: style?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      GamesTexts.nextWeekAutomatic(automaticGame),
                      style: style,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (onTap != null) ...[
            const SizedBox(height: 10),
            FilledButton(
              onPressed: onTap,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: AppColors.text,
                minimumSize: const Size(64, 48),
              ),
              child: const Text(GamesTexts.homeChooseGame),
            ),
          ],
        ],
      ),
    );
  }
}
