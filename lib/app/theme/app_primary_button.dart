import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_palette.dart';

class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    this.label,
    this.onPressed,
    this.enabled = true,
    this.height = 52,
    this.radius = 12,
    this.fontSize = 18,
    this.fontWeight = FontWeight.w500,
    this.child,
    this.fullWidth = true,
    this.backgroundColor,
    this.foregroundColor,
    this.padding,
  }) : assert(label != null || child != null);

  static const lightBackground = AppColors.brand100;

  final String? label;
  final Widget? child;
  final VoidCallback? onPressed;
  final bool enabled;
  final double height;
  final double radius;
  final double fontSize;
  final FontWeight fontWeight;
  final bool fullWidth;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disabledColor = isDark
        ? AppColors.authButtonDisabledDark
        : AppColors.authButtonDisabledLight;

    // Linear gradient is dark-mode only. Light mode is always solid.
    final useGradient = enabled && isDark;
    final solidColor = backgroundColor ?? lightBackground;
    final textColor = enabled
        ? (useGradient
            ? (foregroundColor ?? Colors.black)
            : (foregroundColor ?? Colors.white))
        // Dark disabled sits on Grey 800 — Grey 500 text vanished there.
        : (foregroundColor ?? (isDark ? AppColors.grey400 : AppColors.grey500));

    return SizedBox(
      height: height,
      width: fullWidth ? double.infinity : null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          color: enabled
              ? (useGradient ? null : solidColor)
              : disabledColor,
          gradient: useGradient ? AppPalette.gradient600 : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: BorderRadius.circular(radius),
            overlayColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.pressed)) {
                return Colors.black.withValues(alpha: 0.06);
              }
              return Colors.transparent;
            }),
            child: Padding(
              padding: padding ?? EdgeInsets.zero,
              child: Center(
                child: IconTheme(
                  data: IconThemeData(color: textColor),
                  child: child ??
                      Text(
                        label!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: fontSize,
                          fontWeight: fontWeight,
                          letterSpacing: 0,
                          height: 1,
                          color: textColor,
                        ),
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
