import 'package:flutter/widgets.dart';

/// One page of the parents' tour.
class TourPage {
  const TourPage({
    required this.title,
    required this.body,
    required this.picture,
    this.points = const [],
  });

  final String title;
  final String body;
  final TourPicture picture;

  /// Short lines shown under [body] as a list.
  final List<String> points;
}

/// What a tour page shows above its title.
sealed class TourPicture {
  const TourPicture();
}

/// A picture from the app's assets.
class TourImage extends TourPicture {
  const TourImage(this.asset);

  final String asset;
}

/// An icon in a round frame.
class TourIcon extends TourPicture {
  const TourIcon(this.icon);

  final IconData icon;
}

/// A small drawing of the child's page: a big circle holding its colored
/// circles, so the parents recognise the page when it opens.
class TourChildPagePreview extends TourPicture {
  const TourChildPagePreview();
}

/// A phone with an arrow to a boy or a girl: the parents give the phone to
/// the child.
class TourHandOver extends TourPicture {
  const TourHandOver({required this.childIcon});

  final IconData childIcon;
}
