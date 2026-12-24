import 'package:flutter/material.dart';

import '../../app_shell.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../child_profile/child_profile_texts.dart';
import '../child_profile/current_child.dart';
import '../parent_lock/parent_lock.dart';
import 'child_map/child_map.dart';
import 'child_map/child_place_screen.dart';
import 'widgets/stars_label.dart';

/// The child's page: a calm map with three places, always in the same spot
/// and always open, so the child goes wherever they want.
class ChildDashboardScreen extends StatelessWidget {
  const ChildDashboardScreen({super.key});

  static const double _padding = 20;

  @override
  Widget build(BuildContext context) {
    // The small tab on the side opens the parents' area through the lock.
    return ParentAccessEdge(
      onUnlocked: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AppShell()),
      ),
      child: Scaffold(
        // The sky of the map.
        backgroundColor: AppColors.primarySoft,
        body: SafeArea(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(_padding, _padding, _padding, 4),
                child: Row(
                  children: [
                    Expanded(child: _Greeting()),
                    SizedBox(width: 12),
                    StarsLabel(),
                  ],
                ),
              ),
              Expanded(
                child: ChildMap(
                  onArrived: (place) => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => ChildPlaceScreen(place: place),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting();

  static const double _fontSize = 30;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: CurrentChild.instance,
      builder: (context, child, _) => Text(
        ChildProfileTexts.greeting(child),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontFamily: AppFonts.display,
          fontSize: _fontSize,
          height: 1.25,
          fontWeight: FontWeight.w700,
          color: AppColors.text,
        ),
      ),
    );
  }
}
