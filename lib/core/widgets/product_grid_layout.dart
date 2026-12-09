import 'package:flutter/material.dart';

/// Shared product grid sizing so phone stays 2 columns and iPad gets
/// more columns with wider gaps between cards.
abstract final class ProductGridLayout {
  static const phoneSpacing = 12.0;
  static const tabletSpacing = 20.0;
  /// Matches [HomeProductCard] width / totalHeight (170 / 274).
  static const childAspectRatio = 170 / 274;
  static const tabletShortestSide = 600.0;

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).shortestSide >= tabletShortestSide;

  static int crossAxisCount(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 1000) return 4;
    if (width >= tabletShortestSide) return 3;
    return 2;
  }

  static double spacing(BuildContext context) =>
      isTablet(context) ? tabletSpacing : phoneSpacing;

  static SliverGridDelegate delegate(BuildContext context) {
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: crossAxisCount(context),
      crossAxisSpacing: spacing(context),
      mainAxisSpacing: spacing(context),
      childAspectRatio: childAspectRatio,
    );
  }
}
