import 'package:flutter/material.dart';

import '../../../core/child/child_gender.dart';
import '../../../shared/widgets/section_art.dart';
import '../../../shared/widgets/section_hero.dart';
import '../../../shared/widgets/section_top_bar.dart';
import '../../child_profile/current_child.dart';
import '../../stories/question_stories/data/question_story_repository.dart';
import '../../stories/question_stories/logic/story_progress_tracker.dart';
import '../../stories/question_stories/models/question_story_models.dart';
import '../../stories/question_stories/question_stories_texts.dart';
import '../../stories/question_stories/question_story_launcher.dart';
import '../social_situations_colors.dart';
import '../social_situations_texts.dart';
import '../story_art.dart';
import '../widgets/activity_card.dart';

/// Home screen of the social situations section.
///
/// The cards come from the stories file, so a new story there shows up here
/// with no change to this screen (requirement 21.2).
class SocialSituationsScreen extends StatefulWidget {
  const SocialSituationsScreen({
    super.key,
    required this.onBack,
    this.title,
    this.repository,
    this.tracker,
  });

  /// Goes back to the home tab.
  final VoidCallback onBack;

  /// Replaces the default section title, for example when the child opens
  /// it as stories.
  final String? title;

  /// Where the stories come from. Leave empty to read the app's file.
  final QuestionStoryRepository? repository;

  /// Saves the child's progress. Leave empty to save on the phone.
  final StoryProgressTracker? tracker;

  @override
  State<SocialSituationsScreen> createState() => _SocialSituationsScreenState();
}

class _SocialSituationsScreenState extends State<SocialSituationsScreen> {
  static const double _screenPadding = 20;
  static const double _gap = 16;
  static const double _gridBottomPadding = 8;
  static const double _minCardHeight = 170;
  static const double _maxCardHeight = 230;
  static const int _columnCount = 2;

  late final QuestionStoryRepository _repository =
      widget.repository ?? AssetQuestionStoryRepository();
  late final StoryProgressTracker _tracker =
      widget.tracker ?? StoryProgressTracker();
  late final QuestionStoryLauncher _launcher = QuestionStoryLauncher(
    tracker: _tracker,
  );

  QuestionStoryLibrary? _library;
  bool _hasLoadError = false;
  int _completedStories = 0;

  // The wording the stories are loaded in (3.2).
  late ChildGender _gender = _currentGender;

  // The parents answer before any page opens, so a boy is only a safe
  // default (18.1).
  static ChildGender get _currentGender =>
      CurrentChild.instance.value?.gender ?? ChildGender.boy;

  @override
  void initState() {
    super.initState();
    CurrentChild.instance.addListener(_onChildChanged);
    _load();
  }

  @override
  void dispose() {
    CurrentChild.instance.removeListener(_onChildChanged);
    super.dispose();
  }

  // The parents' tabs stay open behind their settings, so a new gender there
  // reloads the stories. A new name changes nothing in them (3.3).
  void _onChildChanged() {
    if (_currentGender == _gender) return;
    _gender = _currentGender;
    _load();
  }

  Future<void> _load() async {
    if (_hasLoadError) setState(() => _hasLoadError = false);
    final gender = _gender;
    try {
      final library = await _repository.load(gender: gender);
      // Changed while loading: the newer load shows its own stories.
      if (!mounted || gender != _gender) return;
      setState(() => _library = library);
      await _refreshProgress();
    } on Object catch (error) {
      debugPrint('Stories could not be loaded: $error');
      if (mounted && gender == _gender) {
        setState(() => _hasLoadError = true);
      }
    }
  }

  Future<void> _refreshProgress() async {
    final library = _library;
    if (library == null) return;
    final completed = await _tracker.completedCount(
      library.readyStories.map((story) => story.id),
    );
    if (mounted) setState(() => _completedStories = completed);
  }

  Future<void> _open(QuestionStory story) async {
    final library = _library;
    if (library == null) return;
    await _launcher.openStory(context, library: library, story: story);
    await _refreshProgress();
  }

  @override
  Widget build(BuildContext context) {
    final library = _library;
    final storyCount = library?.readyStories.length ?? 0;
    return Scaffold(
      appBar: SectionAppBar(onBack: widget.onBack),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(_screenPadding),
          child: Column(
            children: [
              SectionHero(
                title: widget.title ?? SocialSituationsTexts.sectionTitle,
                subtitle: SocialSituationsTexts.progress(
                  completed: _completedStories,
                  total: storyCount,
                ),
                art: const SectionArt(SectionArtKind.social),
                progress: storyCount == 0 ? 0 : _completedStories / storyCount,
              ),
              const SizedBox(height: _gap),
              Expanded(child: _buildBody(library)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(QuestionStoryLibrary? library) {
    if (_hasLoadError) return _LoadError(onRetry: _load);
    // The file loads in a moment, so nothing moving shows meanwhile.
    if (library == null) return const SizedBox.shrink();
    final stories = library.stories;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardHeight = _cardHeightFor(
          context,
          constraints.maxHeight,
          stories.length,
        );
        return GridView(
          padding: const EdgeInsets.only(bottom: _gridBottomPadding),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: _columnCount,
            mainAxisSpacing: _gap,
            crossAxisSpacing: _gap,
            mainAxisExtent: cardHeight,
          ),
          children: [
            for (final story in stories)
              ActivityCard(
                title: story.title,
                icon: _cardImage(story),
                backgroundColor: SocialSituationsColors.background,
                edgeColor: SocialSituationsColors.edge,
                textColor: SocialSituationsColors.text,
                onTap: () => _open(story),
              ),
          ],
        );
      },
    );
  }

  Widget _cardImage(QuestionStory story) {
    final art = storyArt[story.id];
    if (art != null) return SectionArt(art);

    const fallback = Icon(
      Icons.auto_stories_rounded,
      color: SocialSituationsColors.text,
      size: 56,
    );
    final path = story.cardImage;
    if (path == null) return fallback;
    return Image.asset(
      path,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }

  /// Fills the available height with the card rows, so a normal phone needs
  /// no scrolling. The cards never get smaller than their content needs,
  /// even with a big text size.
  double _cardHeightFor(
    BuildContext context,
    double availableHeight,
    int cardCount,
  ) {
    final textScaler = MediaQuery.textScalerOf(context);
    final rowCount = cardCount == 0 ? 1 : (cardCount / _columnCount).ceil();
    final heightForRows =
        (availableHeight - _gridBottomPadding - _gap * (rowCount - 1)) /
        rowCount;

    return heightForRows
        .clamp(
          textScaler.scale(_minCardHeight),
          textScaler.scale(_maxCardHeight),
        )
        .toDouble();
  }
}

/// A short message when the stories file cannot be read (18.2).
class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            QuestionStoriesTexts.loadError,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onRetry,
            child: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
    );
  }
}
