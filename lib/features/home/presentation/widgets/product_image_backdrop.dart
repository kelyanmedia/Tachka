import 'package:flutter/material.dart';

import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_palette.dart';

/// Shared product / media image well.
///
/// Dark default: [AppPalette.surface] (Grey 800).
/// Pass an explicit [backgroundColor] (e.g. white on cart cards) to override.
class ProductImageBackdrop extends StatelessWidget {
  const ProductImageBackdrop({
    super.key,
    required this.child,
    this.backgroundColor,
    this.logoSize = 120,
  });

  final Widget child;
  final Color? backgroundColor;
  final double logoSize;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = _resolveBackground(
      isDark: isDark,
      palette: palette,
      backgroundColor: backgroundColor,
    );

    return ColoredBox(
      color: background,
      child: Stack(
        fit: StackFit.expand,
        alignment: Alignment.center,
        children: [
          Opacity(
            opacity: isDark ? 0.12 : 0.08,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth.isFinite
                    ? constraints.maxWidth
                    : logoSize;
                return Image.asset(
                  ResImages.logo,
                  width: width,
                  cacheWidth: 160,
                  fit: BoxFit.fitWidth,
                  alignment: Alignment.center,
                );
              },
            ),
          ),
          child,
        ],
      ),
    );
  }

  static Color _resolveBackground({
    required bool isDark,
    required AppPalette palette,
    required Color? backgroundColor,
  }) {
    if (backgroundColor != null) {
      return backgroundColor;
    }
    if (isDark) {
      return palette.surface;
    }
    return Colors.white;
  }
}
