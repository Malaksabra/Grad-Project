import 'package:flutter/material.dart';

import '../../Home/child_map/child_place.dart';
import '../../Home/child_map/place_art.dart';
import '../../child_profile/character/child_friend.dart';
import '../../child_profile/character/child_pose.dart';
import '../../Home/home_style.dart';
import '../models/tour_page.dart';
import '../parents_tour_style.dart';

/// The content of one tour page. It scrolls, so large text sizes still fit.
class TourPageView extends StatelessWidget {
  const TourPageView({super.key, required this.page});

  final TourPage page;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(ParentsTourStyle.padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TourPicture(page: page),
          const SizedBox(height: ParentsTourStyle.padding),
          Text(
            page.title,
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium?.copyWith(
              fontFamily: HomeStyle.headingFont,
              fontWeight: FontWeight.w700,
              color: ParentsTourStyle.title,
            ),
          ),
          const SizedBox(height: ParentsTourStyle.spacing),
          Text(
            page.body,
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(
              fontFamily: HomeStyle.bodyFont,
              color: ParentsTourStyle.body,
            ),
          ),
          for (final point in page.points) _TourPoint(text: point),
        ],
      ),
    );
  }
}

class _TourPicture extends StatelessWidget {
  const _TourPicture({required this.page});

  final TourPage page;

  @override
  Widget build(BuildContext context) {
    return switch (page.picture) {
      TourMascot() => const Center(
        child: ChildFriend(
          height: ParentsTourStyle.pictureHeight,
          pose: ChildPose.waving,
        ),
      ),
      TourIcon(:final icon) => _RoundFrame(
        child: Icon(
          icon,
          size: ParentsTourStyle.iconSize,
          color: ParentsTourStyle.accent,
        ),
      ),
      TourChildPagePreview() => const _RoundFrame(child: _ChildPagePlaces()),
      TourHandOver(:final childIcon) => _RoundFrame(
        child: _HandOver(childIcon: childIcon),
      ),
    };
  }
}

class _RoundFrame extends StatelessWidget {
  const _RoundFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: ParentsTourStyle.iconCircleSize,
        height: ParentsTourStyle.iconCircleSize,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: ParentsTourStyle.iconCircle,
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

/// A phone, an arrow, then the child. In Arabic it reads from right to left,
/// and the arrow turns with the reading direction.
class _HandOver extends StatelessWidget {
  const _HandOver({required this.childIcon});

  final IconData childIcon;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.smartphone_rounded,
            size: ParentsTourStyle.handOverPhoneSize,
            color: ParentsTourStyle.title,
          ),
          const Icon(
            Icons.arrow_forward_rounded,
            size: ParentsTourStyle.handOverArrowSize,
            color: ParentsTourStyle.accent,
          ),
          Icon(
            childIcon,
            size: ParentsTourStyle.handOverChildSize,
            color: ParentsTourStyle.accent,
          ),
        ],
      ),
    );
  }
}

/// The three places of the child's map, laid out like the real page.
class _ChildPagePlaces extends StatelessWidget {
  const _ChildPagePlaces();

  static const Widget _tree = SizedBox.square(
    dimension: ParentsTourStyle.previewPlaceSize,
    child: PlaceArt(ChildPlace.talking),
  );
  static const Widget _house = SizedBox.square(
    dimension: ParentsTourStyle.previewPlaceSize,
    child: PlaceArt(ChildPlace.myDay),
  );
  static const Widget _tent = SizedBox.square(
    dimension: ParentsTourStyle.previewPlaceSize,
    child: PlaceArt(ChildPlace.playing),
  );

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _tent,
        Row(mainAxisSize: MainAxisSize.min, children: [_house, _tree]),
      ],
    );
  }
}

class _TourPoint extends StatelessWidget {
  const _TourPoint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: ParentsTourStyle.spacing),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: ParentsTourStyle.accent,
          ),
          const SizedBox(width: ParentsTourStyle.spacing / 2),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontFamily: HomeStyle.bodyFont,
                color: ParentsTourStyle.body,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
