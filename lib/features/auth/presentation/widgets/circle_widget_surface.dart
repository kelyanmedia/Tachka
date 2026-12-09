import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/common_effect_surface.dart';
import '../theme/auth_theme.dart';

/// How the 56×56 squircle face is rendered.
enum CircleWidgetVariant {
  /// Home app bar — frosted glass (light) / Common dark (dark).
  glass,

  /// Registration CTA — Common radial (light) / Common dark (dark).
  gradient,
}

/// Figma «Circle widget» — 56×56, radius 24, padding 8.
///
/// **Dark Common** (inspect + pixel-matched visual):
/// - Fill: Opacity 10 — black layer @ 10%
/// - Shadow: `#4C4C4C` @ 5%, X 0, Y 4, blur 11.1, spread 0
/// - Soft rim: light catches top-left and fades toward bottom-right
///   (Figma export peaks ~140 on TL edge, ~110 on BR — not a hard 1px glass
///   stroke). Drawn as a 1px gradient stroke, not a solid border.
class CircleWidgetSurface extends StatelessWidget {
  const CircleWidgetSurface({
    super.key,
    required this.child,
    this.onTap,
    this.width = AuthTheme.circleWidgetSize,
    this.height = AuthTheme.circleWidgetSize,
    this.enabled = true,
    this.variant = CircleWidgetVariant.gradient,
    this.showBorder = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double width;
  final double height;
  final bool enabled;
  final CircleWidgetVariant variant;
  final bool showBorder;

  Widget _iconThemedChild({required bool isDark}) {
    if (!isDark) return child;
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
    final radius = BorderRadius.circular(AuthTheme.primaryButtonRadius);
    final themedChild = _iconThemedChild(isDark: isDark);

    if (isDark) {
      return CommonEffectSurface(
        width: width,
        height: height,
        borderRadius: AuthTheme.primaryButtonRadius,
        padding: AuthTheme.circleWidgetPadding,
        enabled: enabled,
        onTap: onTap,
        tintChildInDark: false,
        child: themedChild,
      );
    }

    final border = showBorder
        ? Border.all(
            color: AuthTheme.circleWidgetBorderColor,
            width: AuthTheme.circleWidgetBorderWidth,
          )
        : null;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: enabled ? AuthTheme.commonEffectShadows : null,
      ),
      clipBehavior: Clip.none,
      child: ClipRRect(
        borderRadius: radius,
        child: variant == CircleWidgetVariant.glass
            ? _GlassFace(
                enabled: enabled,
                radius: radius,
                border: border,
                onTap: onTap,
                child: themedChild,
              )
            : _GradientFace(
                enabled: enabled,
                width: width,
                height: height,
                radius: radius,
                border: border,
                onTap: onTap,
                child: themedChild,
              ),
      ),
    );
  }
}

class _GlassFace extends StatelessWidget {
  const _GlassFace({
    required this.enabled,
    required this.radius,
    required this.border,
    required this.onTap,
    required this.child,
  });

  final bool enabled;
  final BorderRadius radius;
  final BoxBorder? border;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(
        sigmaX: AuthTheme.circleWidgetGlassBlurSigma,
        sigmaY: AuthTheme.circleWidgetGlassBlurSigma,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: enabled
              ? AuthTheme.circleWidgetGlassFill
              : AppColors.grey200,
          border: border,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: radius,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _GradientFace extends StatelessWidget {
  const _GradientFace({
    required this.enabled,
    required this.width,
    required this.height,
    required this.radius,
    required this.border,
    required this.onTap,
    required this.child,
  });

  final bool enabled;
  final double width;
  final double height;
  final BorderRadius radius;
  final BoxBorder? border;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: enabled
            ? AuthTheme.commonEffectGradient(width: width, height: height)
            : null,
        color: enabled ? null : AppColors.grey200,
        border: border,
      ),
      child: Material(
        type: MaterialType.transparency,
        clipBehavior: Clip.none,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: radius,
          child: Padding(
            padding: AuthTheme.circleWidgetPadding,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
