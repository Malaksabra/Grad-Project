import 'package:flutter/material.dart';

import '../../stories_colors.dart';
import '../../stories_texts.dart';
import '../question_stories_colors.dart';

/// How a choice looks, depending on what the child did.
enum StoryChoiceState { idle, correct, unavailable }

/// One answer under the question. It can show a small picture above the
/// label. A wrong or unused answer fades and stops reacting to taps.
class StoryChoiceButton extends StatelessWidget {
  const StoryChoiceButton({
    super.key,
    required this.label,
    required this.state,
    required this.onPressed,
    this.imagePath,
  });

  final String label;
  final String? imagePath;
  final StoryChoiceState state;
  final VoidCallback onPressed;

  static const double _radius = 28;
  static const double _edgeHeight = 6;
  static const double _minHeight = 64;
  static const double _padding = 12;
  // Narrower at the sides of a word under a picture, so it stays big.
  static const double _wordSidePadding = 6;
  // The picture fills the top of the button edge to edge (width / height).
  static const double _imageAspectRatio = 1.2;
  static const double _fontSize = 20;
  static const double _unavailableOpacity = 0.45;
  static const double _checkSize = 28;

  bool get _isCorrect => state == StoryChoiceState.correct;
  bool get _isUnavailable => state == StoryChoiceState.unavailable;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(_radius);
    final path = imagePath;

    return Opacity(
      opacity: _isUnavailable ? _unavailableOpacity : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _isCorrect
              ? QuestionStoriesColors.correctBackground
              : StoriesColors.background,
          borderRadius: borderRadius,
          boxShadow: [
            BoxShadow(
              color: _isCorrect
                  ? QuestionStoriesColors.correctEdge
                  : StoriesColors.edge,
              offset: const Offset(0, _edgeHeight),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: borderRadius,
            onTap: state == StoryChoiceState.idle ? onPressed : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _minHeight),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (path != null)
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(_radius),
                      ),
                      child: AspectRatio(
                        aspectRatio: _imageAspectRatio,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // The whole picture shows, nothing is cut off:
                            // a picture of another shape gets white edges,
                            // the same as the pictures' own background.
                            const ColoredBox(color: Colors.white),
                            Image.asset(
                              path,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(
                                    Icons.image_not_supported_outlined,
                                  ),
                            ),
                            // On a picture the check mark sits on its corner,
                            // so it takes no room from the word.
                            if (_isCorrect)
                              const PositionedDirectional(
                                top: _padding / 2,
                                start: _padding / 2,
                                child: _CheckMark(),
                              ),
                          ],
                        ),
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: _padding,
                      horizontal: path == null ? _padding : _wordSidePadding,
                    ),
                    child: path == null
                        ? _textRow(context)
                        : _shortWord(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  TextStyle? _labelStyle(BuildContext context) => Theme.of(context)
      .textTheme
      .titleLarge
      ?.copyWith(color: StoriesColors.text, fontSize: _fontSize);

  // Under a picture the choice is narrow. With a big text size a word would
  // break letter by letter, so it stays on one line and shrinks to fit. The
  // empty text keeps the full line height, so the choices stay equally tall.
  Widget _shortWord(BuildContext context) {
    final style = _labelStyle(context);
    return Stack(
      alignment: Alignment.center,
      children: [
        Text('', style: style),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            textAlign: TextAlign.center,
            style: style,
          ),
        ),
      ],
    );
  }

  // A text-only choice is as wide as the screen, so it wraps normally.
  Widget _textRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (_isCorrect) ...[
          const _CheckMark(),
          const SizedBox(width: _padding / 2),
        ],
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: _labelStyle(context),
          ),
        ),
      ],
    );
  }
}

/// The sign of a correct answer that comes with the green color (15.3).
class _CheckMark extends StatelessWidget {
  const _CheckMark();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      child: Icon(
        Icons.check_circle_rounded,
        color: QuestionStoriesColors.correctEdge,
        size: StoryChoiceButton._checkSize,
        semanticLabel: StoriesTexts.correctAnswer,
      ),
    );
  }
}
