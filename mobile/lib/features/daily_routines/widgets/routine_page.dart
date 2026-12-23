import 'package:flutter/material.dart';

import '../../../shared/widgets/guide_bubble.dart';
import '../../../shared/widgets/section_top_bar.dart';

/// The frame of every routine page: the shared top bar, then the turtle with
/// what to do now, then the page itself.
class RoutinePage extends StatelessWidget {
  const RoutinePage({
    super.key,
    required this.title,
    required this.onBack,
    required this.guidance,
    required this.onListen,
    required this.children,
  });

  final String title;
  final VoidCallback onBack;
  final String guidance;
  final VoidCallback onListen;
  final List<Widget> children;

  static const double _gap = 18;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SectionTopBar(onBack: onBack, title: title),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GuideBubble(text: guidance, onListen: onListen),
                    const SizedBox(height: _gap),
                    ...children,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
