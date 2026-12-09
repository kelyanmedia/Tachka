import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../features/auth/presentation/theme/auth_theme.dart';

/// Figma **Common** surface for any size (circle, pill, or full-width CTA).
///
/// Use for small controls via [CircleWidgetSurface], or for larger buttons when
/// the user asks for **"big com effect"**.
///
/// Dark: Opacity 10 black fill + Common shadow + soft TL→BR rim.
/// Light: caller supplies [lightDecoration] (glass / Gradient 100 / solid).
class CommonEffectSurface extends StatelessWidget {
  const CommonEffectSurface({
    super.key,
    required this.child,
    this.onTap,
    this.width,
    this.height,
    this.borderRadius = AuthTheme.primaryButtonRadius,
    this.padding = EdgeInsets.zero,
    this.enabled = true,
    this.lightDecoration,
    this.tintChildInDark = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double? width;
  final double? height;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final bool enabled;

  /// Used only in light mode. Dark always uses Common fill + shadow + rim.
  final BoxDecoration? lightDecoration;

  /// When true, forces white icon/text color in dark mode.
  final bool tintChildInDark;

  static const darkFillOpacity = 0.10;

  Widget _themedChild({required bool isDark}) {
    if (!isDark || !tintChildInDark) return child;
    return IconTheme(
      data: const IconThemeData(color: AppColors.white),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: AppColors.white),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(borderRadius);
    final themedChild = _themedChild(isDark: isDark);

    if (isDark) {
      return SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            color: Colors.transparent,
            boxShadow: enabled ? AuthTheme.commonEffectShadows : null,
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (enabled) ...[
                  const Opacity(
                    opacity: darkFillOpacity,
                    child: ColoredBox(color: Colors.black),
                  ),
                  CustomPaint(
                    painter: CommonDarkRimPainter(borderRadius: borderRadius),
                  ),
                ] else
                  const ColoredBox(color: AppColors.grey800),
                Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: enabled ? onTap : null,
                    borderRadius: radius,
                    child: Padding(
                      padding: padding,
                      child: Center(child: themedChild),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: (lightDecoration ??
                BoxDecoration(
                  color: enabled ? AppColors.white : AppColors.grey200,
                  borderRadius: radius,
                  boxShadow: enabled ? AuthTheme.commonEffectShadows : null,
                ))
            .copyWith(
          borderRadius: radius,
          boxShadow: enabled
              ? (lightDecoration?.boxShadow ?? AuthTheme.commonEffectShadows)
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: radius,
            child: Padding(
              padding: padding,
              child: Center(child: themedChild),
            ),
          ),
        ),
      ),
    );
  }
}

/// Soft light rim for dark Common — stronger top-left, fades bottom-right.
class CommonDarkRimPainter extends CustomPainter {
  const CommonDarkRimPainter({
    this.borderRadius = AuthTheme.primaryButtonRadius,
  });

  final double borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.5),
      Radius.circular(borderRadius - 0.5),
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..isAntiAlias = true
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.fromRGBO(255, 255, 255, 0.28),
          Color.fromRGBO(255, 255, 255, 0.10),
          Color.fromRGBO(255, 255, 255, 0.04),
        ],
        stops: [0.0, 0.4, 1.0],
      ).createShader(rect);

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant CommonDarkRimPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius;
  }
}
