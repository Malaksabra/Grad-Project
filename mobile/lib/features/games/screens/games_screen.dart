import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/parent_card.dart';
import '../../../shared/widgets/section_art.dart';
import '../../../shared/widgets/section_hero.dart';
import '../../../shared/widgets/section_top_bar.dart';
import '../data/games_plan_storage.dart';
import '../data/practice_storage.dart';
import '../games_colors.dart';
import '../games_styles.dart';
import '../games_texts.dart';
import '../logic/games_settings.dart';
import '../models/game_kind.dart';
import '../practice/game_with_practice.dart';
import '../widgets/games_image.dart';
import '../widgets/parent_plan_panel.dart';
import 'levels_screen.dart';

/// The parent's games section: the child's plan (this week's game, an extra
/// game, today's time, next week's game), then the list of games to try.
/// It owns the settings, so they stay the same while the parent moves
/// between the pages of the section.
class GamesScreen extends StatefulWidget {
  const GamesScreen({
    super.key,
    this.storage,
    this.now,
    this.settings,
    required this.onBack,
  });

  final VoidCallback onBack;

  /// A plan shared with other pages (the Home card). When given, [storage]
  /// and [now] are not used, and the owner disposes it.
  final GamesSettings? settings;

  /// Where the plan is saved. Defaults to the phone's storage.
  final GamesPlanStorage? storage;

  /// The current time. For tests only: lets a test choose the day.
  final DateTime Function()? now;

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  late final GamesSettings _settings;

  @override
  void initState() {
    super.initState();
    _settings =
        widget.settings ??
        GamesSettings(
          widget.storage ?? SharedPreferencesGamesPlanStorage(),
          now: widget.now,
        );
    _settings.load();
  }

  @override
  void dispose() {
    if (widget.settings == null) _settings.dispose();
    super.dispose();
  }

  void _openLevels(GameKind game) {
    // The child may have played since the last time: read it again.
    _settings.load();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LevelsScreen(
          game: game,
          settings: _settings,
          onPlay: (levelIndex) => _openGame(game, levelIndex),
        ),
      ),
    );
  }

  void _openGame(GameKind game, int levelIndex) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameWithPractice(
          game: game,
          levelIndex: levelIndex,
          player: GamePlayer.parent,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SectionAppBar(onBack: widget.onBack),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionHero(
                title: GamesTexts.sectionTitle,
                subtitle: GamesTexts.sectionSubtitle,
                art: SectionArt(SectionArtKind.games),
              ),
              const SizedBox(height: 16),
              ParentPlanPanel(settings: _settings),
              const SizedBox(height: 18),
              Text(
                GamesTexts.tryGamesTitle,
                style: GamesStyles.display(size: 21),
              ),
              Text(
                GamesTexts.levelsGuide,
                style: GamesStyles.body(size: 14.7, color: GamesColors.inkSoft),
              ),
              const SizedBox(height: 10),
              // A new game only needs to be added to GameKind.
              for (final game in GameKind.values) ...[
                _ActivityCard(
                  title: game.title,
                  imagePath: game.image,
                  onTap: () => _openLevels(game),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One game the parent can try: its whole picture and its name.
class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.title,
    required this.imagePath,
    required this.onTap,
  });

  final String title;
  final String imagePath;
  final VoidCallback onTap;

  static const double _pictureSize = 92;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: title,
      excludeSemantics: true,
      child: ParentCard(
        onTap: onTap,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            SizedBox.square(
              dimension: _pictureSize,
              child: WholeGamesImage(imagePath),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: GamesStyles.display(size: 19, color: AppColors.text),
              ),
            ),
            const Icon(
              Icons.play_circle_fill_rounded,
              size: 40,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}
