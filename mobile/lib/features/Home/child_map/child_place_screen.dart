import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../../../shared/widgets/section_art.dart';
import '../../../shared/widgets/section_top_bar.dart';
import '../widgets/stars_label.dart';
import 'child_place.dart';

/// Inside one place of the child's map: its two activities on two big cards.
class ChildPlaceScreen extends StatelessWidget {
  const ChildPlaceScreen({super.key, required this.place});

  final ChildPlace place;

  static const double _padding = 20;
  static const double _gap = 18;
  static const double _smallestCard = 190;

  @override
  Widget build(BuildContext context) {
    final activities = place.activities;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: SectionTopBar(
                    title: place.title,
                    onBack: () => Navigator.of(context).pop(),
                  ),
                ),
                const StarsLabel(),
                const SizedBox(width: _padding),
              ],
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final free =
                      constraints.maxHeight -
                      _padding * 2 -
                      _gap * (activities.length - 1);
                  final height = math.max(
                    _smallestCard,
                    free / activities.length,
                  );
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(_padding),
                    child: Column(
                      spacing: _gap,
                      children: [
                        for (final activity in activities)
                          SizedBox(
                            height: height,
                            width: double.infinity,
                            child: _ActivityCard(activity: activity),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.activity});

  final ChildActivity activity;

  static const double _radius = 28;
  static const double _edge = 5;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      // The solid bottom edge of the children's cards.
      decoration: BoxDecoration(
        color: AppColors.cardEdge,
        borderRadius: BorderRadius.circular(_radius),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: _edge),
        child: Material(
          color: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_radius),
            side: const BorderSide(color: AppColors.cardEdge, width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: activity.page),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
              child: Column(
                spacing: 8,
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: SectionArt(activity.art),
                    ),
                  ),
                  Text(
                    activity.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppFonts.display,
                      fontSize: 24,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
