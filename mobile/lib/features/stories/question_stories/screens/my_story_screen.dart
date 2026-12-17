import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/audio/audio_service.dart';
import '../../../../core/feedback/reaction_overlay.dart';
import '../../stories_colors.dart';
import '../../stories_texts.dart';
import '../../widgets/read_aloud_button.dart';
import '../../widgets/story_navigation_button.dart';
import '../../widgets/story_page_image.dart';
import '../../widgets/story_sentence_card.dart';
import '../logic/question_story_session.dart';

/// The whole story, told by the child with the sentences collected from the
/// correct answers, as a small book that turns its pages by itself.
///
/// Each page shows its picture and its sentence, and plays the sentence's
/// recorded voice. When the voice ends, or after [pageTime] when there is no
/// voice yet, the book turns to the next page. The child can pause it or
/// turn the pages by hand. The last page celebrates, and the child can
/// finish or start the story again (4.4).
class MyStoryScreen extends StatefulWidget {
  const MyStoryScreen({
    super.key,
    required this.title,
    required this.lines,
    required this.onStartAgain,
    this.audio,
    this.pageTime = defaultPageTime,
  });

  final String title;
  final List<ToldLine> lines;

  /// Opens the story again from the beginning, in place of this page.
  final void Function(BuildContext context) onStartAgain;

  /// Plays the recorded voices. Leave empty to use the phone's player.
  final AudioService? audio;

  /// How long a page stays when its voice is not recorded yet.
  final Duration pageTime;

  static const Duration defaultPageTime = Duration(seconds: 5);

  /// The short rest after a voice ends, before the page turns.
  static const Duration restAfterVoice = Duration(milliseconds: 1200);

  @override
  State<MyStoryScreen> createState() => _MyStoryScreenState();
}

class _MyStoryScreenState extends State<MyStoryScreen> {
  static const double _screenPadding = 20;
  static const double _gap = 16;
  static const Duration _turnDuration = Duration(milliseconds: 450);

  late final AudioService _audio = widget.audio ?? AssetAudioService();
  final PageController _pages = PageController();
  final ReactionFeedback _reaction = ReactionFeedback();

  Timer? _timer;
  // Goes up whenever a page starts or the book pauses, so a voice that ends
  // late does not turn a page the child already left.
  int _turn = 0;
  int _index = 0;
  bool _isPlaying = true;

  int get _endIndex => widget.lines.length;
  bool get _isEnd => _index == _endIndex;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showPage(0);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _turn++;
    _pages.dispose();
    _reaction.dispose();
    // No voice goes on after the story is closed (18.3).
    _audio.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _index = index);
    _showPage(index);
  }

  Future<void> _showPage(int index) async {
    _timer?.cancel();
    final turn = ++_turn;
    unawaited(_audio.stop());

    if (index == _endIndex) {
      _reaction.good();
      return;
    }
    if (!_isPlaying) return;

    var wait = widget.pageTime;
    final voice = widget.lines[index].audio;
    if (voice != null) {
      final heard = await _audio.playToEnd(voice);
      if (!mounted || turn != _turn) return;
      if (heard) wait = MyStoryScreen.restAfterVoice;
    }
    _timer = Timer(wait, () => _goTo(index + 1));
  }

  void _goTo(int index) {
    if (!mounted || index < 0 || index > _endIndex) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(index);
    } else {
      _pages.animateToPage(
        index,
        duration: _turnDuration,
        curve: Curves.easeInOut,
      );
    }
  }

  void _togglePlaying() {
    setState(() => _isPlaying = !_isPlaying);
    if (_isPlaying) {
      _showPage(_index);
    } else {
      _timer?.cancel();
      _turn++;
      _audio.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(_screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StorySentenceCard(
                    text: widget.title,
                    backgroundColor: StoriesColors.edge,
                    edgeColor: StoriesColors.text,
                    textColor: Colors.white,
                  ),
                  const SizedBox(height: _gap),
                  Expanded(
                    child: PageView.builder(
                      controller: _pages,
                      onPageChanged: _onPageChanged,
                      itemCount: widget.lines.length + 1,
                      itemBuilder: (context, index) => index == _endIndex
                          ? _EndPage(
                              onStartAgain: () => widget.onStartAgain(context),
                              onFinish: () => Navigator.of(context).pop(),
                            )
                          : _LinePage(line: widget.lines[index], audio: _audio),
                    ),
                  ),
                  const SizedBox(height: _gap),
                  _PageDots(count: widget.lines.length + 1, current: _index),
                  if (!_isEnd) ...[
                    const SizedBox(height: _gap),
                    _Controls(
                      isPlaying: _isPlaying,
                      onPrevious: _index > 0 ? () => _goTo(_index - 1) : null,
                      onTogglePlaying: _togglePlaying,
                      onNext: () => _goTo(_index + 1),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Positioned.fill(child: ReactionOverlay(feedback: _reaction)),
        ],
      ),
    );
  }
}

/// One page of the book: the picture and the sentence the child told.
class _LinePage extends StatelessWidget {
  const _LinePage({required this.line, required this.audio});

  final ToldLine line;
  final AudioService audio;

  static const double _imageRadius = 24;
  static const double _gap = 16;
  // The pictures are made at this shape, so the whole picture is visible.
  static const double _imageAspectRatio = 1024 / 559;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(_imageRadius),
            child: AspectRatio(
              aspectRatio: _imageAspectRatio,
              child: _SlowZoom(
                child: StoryPageImage(
                  imagePath: line.image,
                  fallbackColor: StoriesColors.background,
                ),
              ),
            ),
          ),
          const SizedBox(height: _gap),
          StorySentenceCard(
            text: line.text,
            backgroundColor: StoriesColors.background,
            edgeColor: StoriesColors.edge,
            textColor: StoriesColors.text,
            trailing: ReadAloudButton(
              audioPath: line.audio,
              audio: audio,
              color: StoriesColors.text,
            ),
          ),
        ],
      ),
    );
  }
}

/// Moves slowly closer to the picture while its page is shown, so the
/// still pictures feel alive. It stays still when the phone is set to
/// reduce motion (15.4).
class _SlowZoom extends StatefulWidget {
  const _SlowZoom({required this.child});

  final Widget child;

  static const Duration duration = Duration(seconds: 6);
  static const double _closer = 0.08;

  @override
  State<_SlowZoom> createState() => _SlowZoomState();
}

class _SlowZoomState extends State<_SlowZoom>
    with SingleTickerProviderStateMixin {
  late final AnimationController _zoom = AnimationController(
    vsync: this,
    duration: _SlowZoom.duration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _zoom.stop();
      _zoom.value = 0;
    } else if (!_zoom.isAnimating && !_zoom.isCompleted) {
      _zoom.forward();
    }
  }

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _zoom,
      builder: (context, child) => Transform.scale(
        scale: 1 + _SlowZoom._closer * Curves.easeOut.transform(_zoom.value),
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// The last page: a star, a word of praise, and the way out.
class _EndPage extends StatelessWidget {
  const _EndPage({required this.onStartAgain, required this.onFinish});

  final VoidCallback onStartAgain;
  final VoidCallback onFinish;

  static const double _starSize = 120;
  static const double _gap = 16;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.star_rounded,
                size: _starSize,
                color: ReactionOverlay.starColor,
              ),
              const SizedBox(height: _gap),
              Text(
                StoriesTexts.theEnd,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: StoriesColors.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: _gap * 2),
              StoryNavigationButton(
                label: StoriesTexts.startAgain,
                backgroundColor: StoriesColors.background,
                edgeColor: StoriesColors.edge,
                textColor: StoriesColors.text,
                onPressed: onStartAgain,
              ),
              const SizedBox(height: _gap),
              StoryNavigationButton(
                label: StoriesTexts.finish,
                backgroundColor: StoriesColors.background,
                edgeColor: StoriesColors.edge,
                textColor: StoriesColors.text,
                onPressed: onFinish,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small dots that show which page of the book is open.
class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  static const double _size = 10;
  static const double _currentWidth = 24;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == current ? _currentWidth : _size,
              height: _size,
              decoration: BoxDecoration(
                color: i == current
                    ? StoriesColors.edge
                    : StoriesColors.edge.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(_size),
              ),
            ),
        ],
      ),
    );
  }
}

/// Previous page, pause or go on, and next page.
class _Controls extends StatelessWidget {
  const _Controls({
    required this.isPlaying,
    required this.onPrevious,
    required this.onTogglePlaying,
    required this.onNext,
  });

  final bool isPlaying;
  final VoidCallback? onPrevious;
  final VoidCallback onTogglePlaying;
  final VoidCallback onNext;

  /// Big enough for a child's finger (15.2).
  static const double size = 64;
  static const double _iconSize = 36;

  Widget _button({
    required String tooltip,
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return IconButton.filled(
      tooltip: tooltip,
      constraints: const BoxConstraints.tightFor(width: size, height: size),
      iconSize: _iconSize,
      style: IconButton.styleFrom(
        backgroundColor: StoriesColors.background,
        foregroundColor: StoriesColors.text,
        disabledBackgroundColor: StoriesColors.background.withValues(
          alpha: 0.4,
        ),
        disabledForegroundColor: StoriesColors.text.withValues(alpha: 0.4),
      ),
      onPressed: onPressed,
      icon: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The arrows follow the reading direction, so in Arabic "previous"
    // points right.
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _button(
          tooltip: StoriesTexts.previous,
          icon: Icons.arrow_back_rounded,
          onPressed: onPrevious,
        ),
        _button(
          tooltip: isPlaying ? StoriesTexts.pause : StoriesTexts.play,
          icon: isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
          onPressed: onTogglePlaying,
        ),
        _button(
          tooltip: StoriesTexts.next,
          icon: Icons.arrow_forward_rounded,
          onPressed: onNext,
        ),
      ],
    );
  }
}
