import 'dart:ui';

import 'package:flutter/material.dart';

/// Figma navigation / glass surface — «Effect 100».
///
/// Colors: Opacity 65 · `#FFFFFF` @ 65%
/// Shadows: Effect 100 · X0 Y2 · Blur 8.2 · Spread 0 · `#000000` @ 4%
/// Effects: Effect 100 · background blur
abstract final class FigmaEffect100 {
  /// `#FFFFFF` at 65%.
  static const lightFill = Color.fromRGBO(255, 255, 255, 0.65);

  /// Grey1000 (`#1A1A1A`) at 65% for dark surfaces.
  static const darkFill = Color.fromRGBO(26, 26, 26, 0.65);

  /// Shadows and blurs → Effect 100 (drop shadow).
  static const shadow = BoxShadow(
    color: Color.fromRGBO(0, 0, 0, 0.04),
    offset: Offset(0, 2),
    blurRadius: 8.2,
    spreadRadius: 0,
  );

  /// Effects → Effect 100 (background blur). Flutter sigma ≈ Figma px / 2.
  static const backgroundBlurPx = 20.0;

  static ImageFilter get backgroundBlurFilter {
    if (backgroundBlurPx <= 0) {
      return ImageFilter.blur(sigmaX: 0, sigmaY: 0);
    }
    final sigma = backgroundBlurPx / 2;
    return ImageFilter.blur(
      sigmaX: sigma,
      sigmaY: sigma,
      tileMode: TileMode.clamp,
    );
  }
}

/// Frosted Figma surface: shadow outside clip → backdrop blur → translucent fill.
class FigmaEffect100Surface extends StatelessWidget {
  const FigmaEffect100Surface({
    super.key,
    required this.borderRadius,
    required this.fill,
    required this.child,
    this.gradient,
    this.applyBackgroundBlur = true,
    this.blurPx,
    this.border,
    this.boxShadow,
  });

  final BorderRadius borderRadius;
  final Color fill;
  final Gradient? gradient;
  final Widget child;
  final bool applyBackgroundBlur;

  /// Overrides [FigmaEffect100.backgroundBlurPx] when set.
  final double? blurPx;
  final BoxBorder? border;
  final List<BoxShadow>? boxShadow;

  ImageFilter get _blurFilter {
    final px = blurPx ?? FigmaEffect100.backgroundBlurPx;
    if (px <= 0) {
      return ImageFilter.blur(sigmaX: 0, sigmaY: 0);
    }
    final sigma = px / 2;
    return ImageFilter.blur(
      sigmaX: sigma,
      sigmaY: sigma,
      tileMode: TileMode.clamp,
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget face = DecoratedBox(
      decoration: BoxDecoration(
        color: gradient == null ? fill : null,
        gradient: gradient,
        borderRadius: borderRadius,
        border: border,
      ),
      child: child,
    );

    final blurPx = this.blurPx ?? FigmaEffect100.backgroundBlurPx;
    // sigma 0 still allocates a saveLayer — skip the filter entirely.
    if (applyBackgroundBlur && blurPx > 0) {
      face = BackdropFilter(
        filter: _blurFilter,
        child: face,
      );
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: boxShadow ?? const [FigmaEffect100.shadow],
      ),
      clipBehavior: Clip.none,
      child: ClipRRect(
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: face,
      ),
    );
  }
}
