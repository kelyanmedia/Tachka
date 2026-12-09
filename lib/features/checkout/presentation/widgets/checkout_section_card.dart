import 'package:flutter/material.dart';

import '../../../../app/theme/app_palette.dart';

class CheckoutSectionCard extends StatelessWidget {
  const CheckoutSectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = cardRadius,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;

  static const cardRadius = 12.0;
  static const summaryCardRadius = 20.0;
  static const widgetBorder = Color(0x30A1988F);
  static const fieldFill = Color(0xFFF5F5F5);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: padding,
      // Dark: solid Grey 800, no border (Figma summary/detail cards).
      decoration: isDark
          ? BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(radius),
            )
          : palette.cardDecoration(radius: radius, withShadow: false),
      child: child,
    );
  }
}
