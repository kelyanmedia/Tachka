import 'package:flutter/material.dart';

import '../../app/theme/app_assets.dart';
import '../../app/theme/app_palette.dart';
import 'tap_area.dart';

abstract final class AppBackMetrics {
  /// Matches `assets/icons/back_button.png` (40×40).
  static const iconSize = 40.0;

  /// Minimum touch target (Material [kMinInteractiveDimension]).
  static const tapTargetSize = 48.0;
}

/// Design-system back icon from `assets/icons/back_button.png`.
class AppBackArrowIcon extends StatelessWidget {
  const AppBackArrowIcon({
    super.key,
    this.color,
    this.size = AppBackMetrics.iconSize,
  });

  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    // Dark: white; light: black (palette.backIcon).
    final tint = color ?? context.palette.backIcon;

    return Image.asset(
      ResIcons.backButton,
      width: size,
      height: size,
      fit: BoxFit.contain,
      gaplessPlayback: true,
      color: tint,
      colorBlendMode: BlendMode.srcIn,
    );
  }
}

/// Tappable back control used across app headers — icon only, no circle.
class AppBackButton extends StatelessWidget {
  const AppBackButton({
    super.key,
    this.onPressed,
    this.color,
    this.size = AppBackMetrics.iconSize,
  });

  final VoidCallback? onPressed;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return TapArea(
      onTap: onPressed,
      child: SizedBox(
        width: AppBackMetrics.tapTargetSize,
        height: AppBackMetrics.tapTargetSize,
        child: Center(
          child: AppBackArrowIcon(
            color: color,
            size: size,
          ),
        ),
      ),
    );
  }
}
