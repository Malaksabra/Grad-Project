import 'package:flutter/material.dart';

import '../Home/home_style.dart';
import '../child_profile/current_child.dart';
import '../child_profile/models/child_profile.dart';
import 'models/tour_page.dart';
import 'parents_tour_texts.dart';

/// The pages of the tour, in order. Built each time the tour opens, so the
/// words match the child's gender the parents just chose.
List<TourPage> parentsTourPages() => [
  TourPage(
    title: ParentsTourTexts.welcomeTitle,
    body: ParentsTourTexts.welcomeBody.current,
    picture: const TourImage(HomeAssets.bear),
  ),
  TourPage(
    title: ParentsTourTexts.childPageTitle.current,
    body: ParentsTourTexts.childPageBody.current,
    picture: const TourChildPagePreview(),
  ),
  TourPage(
    title: ParentsTourTexts.openParentsTitle,
    body: ParentsTourTexts.openParentsBody.current,
    picture: const TourIcon(Icons.swipe_right_rounded),
  ),
  TourPage(
    title: ParentsTourTexts.parentsAreaTitle,
    body: ParentsTourTexts.parentsAreaBody.current,
    points: [
      for (final point in ParentsTourTexts.parentsAreaPoints) point.current,
    ],
    picture: const TourIcon(Icons.family_restroom_rounded),
  ),
  TourPage(
    title: ParentsTourTexts.readyTitle,
    body: ParentsTourTexts.readyBody.current,
    picture: TourHandOver(childIcon: _childIcon()),
  ),
];

IconData _childIcon() => CurrentChild.instance.value?.gender == ChildGender.girl
    ? Icons.girl_rounded
    : Icons.boy_rounded;
