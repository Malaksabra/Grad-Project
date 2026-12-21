import 'package:flutter/material.dart';

import '../models/tour_page.dart';
import '../parents_tour_pages.dart';
import '../parents_tour_style.dart';
import '../parents_tour_texts.dart';
import '../widgets/tour_dots.dart';
import '../widgets/tour_page_view.dart';

/// A short tour of the app for the parents, shown once on the first launch
/// right before the child's page. They can skip it at any time: [onDone]
/// runs when they skip or reach the end.
class ParentsTourScreen extends StatefulWidget {
  const ParentsTourScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<ParentsTourScreen> createState() => _ParentsTourScreenState();
}

class _ParentsTourScreenState extends State<ParentsTourScreen> {
  final PageController _controller = PageController();
  late final List<TourPage> _pages = parentsTourPages();
  int _current = 0;

  bool get _isFirstPage => _current == 0;
  bool get _isLastPage => _current == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    _controller.animateToPage(
      page,
      duration: ParentsTourStyle.pageChange,
      curve: Curves.easeInOut,
    );
  }

  void _next() => _isLastPage ? widget.onDone() : _goTo(_current + 1);

  void _back() => _goTo(_current - 1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ParentsTourStyle.background,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Visibility(
                visible: !_isLastPage,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: TextButton(
                  onPressed: widget.onDone,
                  child: const Text(ParentsTourTexts.skip),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (page) => setState(() => _current = page),
                children: [for (final page in _pages) TourPageView(page: page)],
              ),
            ),
            TourDots(count: _pages.length, current: _current),
            Padding(
              padding: const EdgeInsets.all(ParentsTourStyle.padding),
              child: _TourButtons(
                isFirstPage: _isFirstPage,
                isLastPage: _isLastPage,
                onNext: _next,
                onBack: _back,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TourButtons extends StatelessWidget {
  const _TourButtons({
    required this.isFirstPage,
    required this.isLastPage,
    required this.onNext,
    required this.onBack,
  });

  final bool isFirstPage;
  final bool isLastPage;
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    const buttonSize = Size.fromHeight(ParentsTourStyle.minButtonHeight);

    return Row(
      children: [
        Expanded(
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ParentsTourStyle.accent,
              minimumSize: buttonSize,
            ),
            onPressed: onNext,
            child: Text(
              isLastPage ? ParentsTourTexts.start : ParentsTourTexts.next,
            ),
          ),
        ),
        // There is nothing to go back to on the first page.
        if (!isFirstPage) ...[
          const SizedBox(width: ParentsTourStyle.spacing),
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: ParentsTourStyle.title,
                minimumSize: buttonSize,
              ),
              onPressed: onBack,
              child: const Text(ParentsTourTexts.back),
            ),
          ),
        ],
      ],
    );
  }
}
