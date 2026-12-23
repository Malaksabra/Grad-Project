import 'package:flutter/material.dart';

import '../../../../shared/widgets/section_art.dart';
import '../../stories_colors.dart';
import '../../stories_texts.dart';
import '../../widgets/story_navigation_button.dart';

/// A friendly page for an activity whose story is not ready yet, with a
/// clear back button (requirement 9.2). It gives no stars and saves no
/// progress.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({
    super.key,
    required this.title,
    this.imagePath,
    this.art,
  });

  final String title;
  final String? imagePath;

  /// The drawing of the story's card, shown instead of [imagePath].
  final SectionArtKind? art;

  static const double _screenPadding = 24;
  static const double _gap = 20;
  static const double _imageSize = 180;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final path = imagePath;
    final drawing = art;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(_screenPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox.square(
                  dimension: _imageSize,
                  child: drawing != null
                      ? Center(child: SectionArt(drawing))
                      : path == null
                      ? const Icon(
                          Icons.auto_stories_rounded,
                          size: _imageSize / 2,
                          color: StoriesColors.main,
                        )
                      : Image.asset(
                          path,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.image_not_supported_outlined,
                                color: StoriesColors.main,
                              ),
                        ),
                ),
                const SizedBox(height: _gap),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall?.copyWith(
                    color: StoriesColors.text,
                  ),
                ),
                const SizedBox(height: _gap / 2),
                Text(
                  StoriesTexts.comingSoonTitle,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineMedium?.copyWith(
                    color: StoriesColors.main,
                  ),
                ),
                const SizedBox(height: _gap / 2),
                Text(
                  StoriesTexts.comingSoonBody,
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium?.copyWith(
                    color: StoriesColors.text,
                  ),
                ),
                const SizedBox(height: _gap * 2),
                StoryNavigationButton(
                  label: StoriesTexts.back,
                  backgroundColor: StoriesColors.main,
                  edgeColor: StoriesColors.mainEdge,
                  textColor: StoriesColors.onMain,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
