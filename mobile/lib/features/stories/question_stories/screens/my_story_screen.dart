import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/audio/audio_service.dart';
import '../../../../core/feedback/reaction_overlay.dart';
import '../../stories_colors.dart';
import '../../stories_texts.dart';
import '../../widgets/read_aloud_button.dart';
import '../../widgets/story_navigation_button.dart';
import '../../widgets/story_page_image.dart';
import '../../widgets/story_subtitle.dart';
import '../logic/question_story_session.dart';

/// The whole story, told by the child with the sentences collected from the
/// correct answers, played like a short film that turns its pages by itself.
///
/// The phone turns sideways and each picture fills the screen, with its
/// sentence as a subtitle and its recorded voice. When the voice ends, or
/// after [pageTime] when there is no voice yet, the next page comes. The
/// child can pause or turn the pages by hand. The last page celebrates, and
/// the child can finish or start the story again (4.4).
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

  /// The book is watched with the phone sideways, like a film.
  static const List<DeviceOrientation> orientations = [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  @override
  State<MyStoryScreen> createState() => _MyStoryScreenState();
}

class _MyStoryScreenState extends State<MyStoryScreen> {
  static const double _edge = 12;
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
    // Sideways and with no bars, so the picture fills the whole screen.
    SystemChrome.setPreferredOrientations(MyStoryScreen.orientations);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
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
    // The rest of the app turns freely again and shows its bars.
    SystemChrome.setPreferredOrientations(const []);
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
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
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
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
          // The buttons float over the picture.
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(_edge),
              child: Column(
                children: [
                  _TopBar(
                    title: widget.title,
                    showButtons: !_isEnd,
                    isPlaying: _isPlaying,
                    onClose: () => Navigator.of(context).pop(),
                    onTogglePlaying: _togglePlaying,
                    dots: _PageDots(
                      count: widget.lines.length + 1,
                      current: _index,
                    ),
                  ),
                  if (!_isEnd)
                    Expanded(
                      child: Row(
                        children: [
                          // In Arabic "previous" sits on the right and its
                          // arrow points right.
                          _RoundButton(
                            tooltip: StoriesTexts.previous,
                            icon: Icons.arrow_back_rounded,
                            onPressed: _index > 0
                                ? () => _goTo(_index - 1)
                                : null,
                          ),
                          const Spacer(),
                          _RoundButton(
                            tooltip: StoriesTexts.next,
                            icon: Icons.arrow_forward_rounded,
                            onPressed: () => _goTo(_index + 1),
                          ),
                        ],
                      ),
                    ),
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

/// One page of the book: the picture filling the screen, and the sentence
/// the child told as a subtitle.
class _LinePage extends StatelessWidget {
  const _LinePage({required this.line, required this.audio});

  final ToldLine line;
  final AudioService audio;

  // Room on each side for the previous and next buttons.
  static const double _sideRoom = 96;
  static const double _bottom = 16;
  static const double _radius = 16;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: _SlowZoom(
            child: StoryPageImage(
              imagePath: line.image,
              fallbackColor: StoriesColors.background,
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                _sideRoom,
                0,
                _sideRoom,
                _bottom,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(_radius),
                child: StorySubtitle(
                  text: line.text,
                  trailing: ReadAloudButton(
                    audioPath: line.audio,
                    audio: audio,
                    color: StorySubtitle.textColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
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
  // Only a little closer, so the picture stays almost whole.
  static const double _closer = 0.04;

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

  static const double _starSize = 110;
  static const double _gap = 16;
  static const double _maxWidth = 640;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.white,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(_gap),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - _gap * 2,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxWidth),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: _starSize,
                        color: ReactionOverlay.starColor,
                      ),
                      const SizedBox(width: _gap),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              StoriesTexts.theEnd,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    color: StoriesColors.text,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: _gap * 1.5),
                            Row(
                              children: [
                                Expanded(
                                  child: StoryNavigationButton(
                                    label: StoriesTexts.startAgain,
                                    backgroundColor: StoriesColors.background,
                                    edgeColor: StoriesColors.edge,
                                    textColor: StoriesColors.text,
                                    onPressed: onStartAgain,
                                  ),
                                ),
                                const SizedBox(width: _gap),
                                Expanded(
                                  child: StoryNavigationButton(
                                    label: StoriesTexts.finish,
                                    backgroundColor: StoriesColors.background,
                                    edgeColor: StoriesColors.edge,
                                    textColor: StoriesColors.text,
                                    onPressed: onFinish,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Close and the title on one side, the page dots in the middle, and pause
/// or go on on the other side.
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.showButtons,
    required this.isPlaying,
    required this.onClose,
    required this.onTogglePlaying,
    required this.dots,
  });

  final String title;
  final bool showButtons;
  final bool isPlaying;
  final VoidCallback onClose;
  final VoidCallback onTogglePlaying;
  final Widget dots;

  static const double _gap = 8;

  @override
  Widget build(BuildContext context) {
    if (!showButtons) return dots;
    return Row(
      children: [
        _RoundButton(
          tooltip: StoriesTexts.back,
          icon: Icons.close_rounded,
          onPressed: onClose,
        ),
        const SizedBox(width: _gap),
        Flexible(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_RoundButton.size),
            child: Container(
              color: _RoundButton.background,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        Expanded(child: dots),
        _RoundButton(
          tooltip: isPlaying ? StoriesTexts.pause : StoriesTexts.play,
          icon: isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
          onPressed: onTogglePlaying,
        ),
      ],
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
                    : Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(_size),
                border: Border.all(color: Colors.black26),
              ),
            ),
        ],
      ),
    );
  }
}

/// A see-through round button that floats over the picture.
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  /// Big enough for a child's finger (15.2).
  static const double size = 64;
  static const double _iconSize = 36;
  static const Color background = Color(0x8C000000);

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      tooltip: tooltip,
      constraints: const BoxConstraints.tightFor(width: size, height: size),
      iconSize: _iconSize,
      style: IconButton.styleFrom(
        backgroundColor: background,
        foregroundColor: Colors.white,
        disabledBackgroundColor: background.withValues(alpha: 0.2),
        disabledForegroundColor: Colors.white38,
      ),
      onPressed: onPressed,
      icon: Icon(icon),
    );
  }
}
