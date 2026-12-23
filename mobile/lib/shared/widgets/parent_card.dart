import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// The white card used all over the app: a thin line and a soft shadow, so it
/// always stands out from the page, and a ripple when it can be tapped.
class ParentCard extends StatelessWidget {
  const ParentCard({
    super.key,
    required this.child,
    this.onTap,
    this.color = AppColors.card,
    this.borderColor = AppColors.line,
    this.padding = const EdgeInsets.all(padding16),
  });

  static const double padding16 = 16;
  static const double radius = 24;

  static const List<BoxShadow> shadow = [
    BoxShadow(color: AppColors.shadow, blurRadius: 14, offset: Offset(0, 5)),
  ];

  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final Color borderColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: corners, boxShadow: shadow),
      child: Material(
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: corners,
          side: BorderSide(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// A rounded square with a soft color behind an icon or a small picture. It
/// sits on white cards.
class SoftIconBox extends StatelessWidget {
  const SoftIconBox({
    super.key,
    required this.child,
    this.color = AppColors.primarySoft,
    this.size = defaultSize,
  });

  static const double defaultSize = 52;
  static const double _radius = 16;

  final Widget child;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(_radius),
      ),
      child: child,
    );
  }
}
