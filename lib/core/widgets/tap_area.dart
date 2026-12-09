import 'package:flutter/material.dart';

abstract final class AppTapStyles {
  static const overlayColor = WidgetStatePropertyAll<Color>(Colors.transparent);

  static ButtonStyle filledButtonStyle({
    required Color backgroundColor,
    required Color foregroundColor,
    required OutlinedBorder shape,
    double elevation = 0,
  }) {
    return FilledButton.styleFrom(
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      shape: shape,
      elevation: elevation,
    ).copyWith(overlayColor: overlayColor);
  }

  static ButtonStyle iconButtonStyle({
    VisualDensity? visualDensity,
    EdgeInsetsGeometry? padding,
    BoxConstraints? constraints,
  }) {
    return IconButton.styleFrom(
      visualDensity: visualDensity,
      padding: padding,
      minimumSize: constraints != null ? Size.zero : null,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ).copyWith(overlayColor: overlayColor);
  }
}

class TapArea extends StatelessWidget {
  const TapArea({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius,
    this.color = Colors.transparent,
  });

  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Material(
        color: color,
        borderRadius: borderRadius,
        child: child,
      ),
    );
  }
}
