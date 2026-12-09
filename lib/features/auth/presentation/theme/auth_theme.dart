import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';

abstract final class AuthTheme {
  static bool isDark(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  /// Light: Grey 100 `#F2F2F2`. Dark keeps theme scaffold (transparent backdrop).
  static Color scaffoldBackground(BuildContext context) {
    if (isDark(context)) {
      return Theme.of(context).scaffoldBackgroundColor;
    }
    return AppColors.grey100;
  }

  static Color hintColor(BuildContext context) {
    // Dark: Figma Grey 500 `#999999` (Body 1). Light: Grey 300.
    return isDark(context) ? AppColors.grey500 : AppColors.grey300;
  }

  static Color labelColor(BuildContext context) {
    // Dark: Figma Grey 300 `#CCCCCC` (Caption). Light: Brand 300.
    return isDark(context) ? AppColors.grey300 : AppColors.brand300;
  }

  static Color linkColor(BuildContext context) {
    return AppColors.brand100;
  }

  static Color footerTextColor(BuildContext context) {
    return context.palette.subtitle;
  }

  static Color subtitleColor(BuildContext context) {
    return context.palette.subtitle;
  }

  static Color buttonEnabledTextColor(BuildContext context) {
    // Dark Gradient 600 face uses black label (Figma). Light Brand 100 → white.
    return isDark(context) ? AppColors.black : AppColors.white;
  }

  static Color buttonDisabledTextColor(BuildContext context) {
    return AppColors.grey500;
  }

  /// Primary L — enabled fill (light). Dark uses [AppPalette.gradient600].
  static Color primaryButtonFill(BuildContext context) {
    return AppColors.brand100;
  }

  /// Primary L — disabled fill.
  static Color primaryButtonDisabledFill(BuildContext context) {
    return isDark(context)
        ? AppColors.authButtonDisabledDark
        : AppColors.authButtonDisabledLight;
  }

  static const primaryButtonHeight = 56.0;
  static const primaryButtonMinHeight = 48.0;
  static const primaryButtonMaxWidth = 420.0;
  static const primaryButtonRadius = 24.0;
  static const primaryButtonPadding = EdgeInsets.fromLTRB(16, 10, 16, 10);
  static const primaryButtonGap = 8.0;

  /// Effect 100 — drop shadow under Secondary L (not painted on the face).
  static const secondaryButtonShadow = BoxShadow(
    color: Color(0x0A000000),
    offset: Offset(0, 2),
    blurRadius: 8.2,
    spreadRadius: 0,
  );

  /// Figma «Common» — Shadows and blurs (drop shadow under the control).
  /// Same in light & dark: `#4C4C4C` @ 5%, X 0, Y 4, blur 11.1, spread 0.
  /// Equivalent: `Color(0x0D4C4C4C)`.
  static const commonEffectShadow = BoxShadow(
    color: Color(0x0D4C4C4C),
    offset: Offset(0, 4),
    blurRadius: 11.1,
    spreadRadius: 0,
  );

  static const commonEffectShadows = [commonEffectShadow];

  /// @deprecated Use [commonEffectShadow].
  static const circleWidgetShadow = commonEffectShadow;

  static const circleWidgetPadding = EdgeInsets.all(8);
  static const circleWidgetSize = 56.0;
  static const circleWidgetGap = 10.0;

  /// Figma dark Common fill — Opacity/Opacity 10: `#000000` @ 10%.
  static const commonEffectDarkFill = Color.fromRGBO(0, 0, 0, 0.10);

  /// Like icon frame inside circle widget (Figma).
  static const likeIconFrameWidth = 25.0;
  static const likeIconFrameHeight = 24.0;
  static const likeIconWidth = 19.0;
  static const likeIconHeight = 16.0;
  static const likeIconInset = EdgeInsets.only(left: 3, top: 4);
  static const likeIconStrokeWidth = 1.5;
  static const likeIconColor = AppColors.black;

  /// Home app bar glass squircle — frosted white, not the dark gradient face.
  static const circleWidgetGlassBlurSigma = 12.0;
  static const circleWidgetGlassFill = Color(0xD9FFFFFF); // ~85% white
  static const circleWidgetBorderColor = AppColors.white;
  static const circleWidgetBorderWidth = 1.0;

  /// Wishlist count badge on the home app bar like button.
  static const wishlistBadgeSize = 20.0;
  static const wishlistBadgeBorderWidth = 2.0;
  static const wishlistBadgeColor = AppColors.brand100;

  /// Figma «Common» — Effects (Gradient/Gradient 100 radial fill).
  ///
  /// Soft radial: mostly white face, `#999999` only at the outer rim.
  /// [width]/[height] scale X so wide pills keep elliptical falloff.
  static RadialGradient commonEffectGradient({
    required double width,
    required double height,
  }) {
    final aspectScale = width / height;
    final isSquare = (width - height).abs() < 0.5;

    return RadialGradient(
      center: Alignment.center,
      focal: Alignment.center,
      // Extend past the shape so the face stays light like Figma (~#FAFAFA).
      radius: isSquare ? 2.4 : 1.6,
      colors: const [
        AppColors.white,
        AppColors.white,
        AppColors.grey500,
      ],
      stops: const [0, 0.88, 1],
      transform: _CircleWidgetGradientTransform(aspectScale),
    );
  }

  /// @deprecated Use [commonEffectGradient].
  static RadialGradient circleWidgetGradient({
    required double width,
    required double height,
  }) =>
      commonEffectGradient(width: width, height: height);

  /// Registration success modal — spacing from Figma frame (~2× export).
  static const registrationSuccessSheetRadius = 40.0;
  static const registrationSuccessSheetOuterPadding = 24.0;
  static const registrationSuccessSheetPadding =
      EdgeInsets.fromLTRB(24, 48, 24, 24);
  static const registrationSuccessIllustrationHeight = 140.0;
  static const registrationSuccessIllustrationToTitle = 28.0;
  static const registrationSuccessTitleToSubtitle = 12.0;
  static const registrationSuccessSubtitleToButton = 24.0;

  static const registrationSuccessTextHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  static LinearGradient? authButtonGradient(BuildContext context) {
    return null;
  }

  static Color fieldFillColor(BuildContext context) {
    // Dark: Figma Grey 800 `#4C4C4C`. Light: white.
    return isDark(context) ? AppColors.authFieldFillDark : AppColors.authFieldFill;
  }

  static Color fieldTextColor(BuildContext context) {
    return isDark(context) ? AppColors.authFieldTextDark : AppColors.black;
  }

  static Color screenTitleColor(BuildContext context) {
    return isDark(context) ? AppColors.white : AppColors.lightText;
  }

  static Color iconColor(BuildContext context) {
    return context.palette.fieldIcon;
  }

  /// Dark fields are borderless (solid Grey 800). Light: no stroke + soft shadow.
  static Color fieldBorderColor(BuildContext context) {
    return Colors.transparent;
  }

  static Color languageChipFillColor(BuildContext context) {
    return isDark(context)
        ? AppColors.authLanguageChipFillDark
        : AppColors.white;
  }

  static Color languageChipTextColor(BuildContext context) {
    return isDark(context) ? AppColors.white : AppColors.black;
  }

  static const languageChipHeight = 40.0;
  static const languageChipRadius = 16.0;
  static const languageChipPadding = EdgeInsets.fromLTRB(16, 8, 16, 8);
  static const languageChipGap = 8.0;
  static const languageChipFlagWidth = 22.0;
  static const languageChipFlagHeight = 16.0;
  static const languageChipFlagRadius = 4.0;
}

/// Scales the radial gradient on X so wide pills match Figma's stretched fill.
final class _CircleWidgetGradientTransform extends GradientTransform {
  const _CircleWidgetGradientTransform(this.scaleX);

  final double scaleX;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final center = bounds.center;
    return Matrix4.identity()
      ..translateByDouble(center.dx, center.dy, 0, 1)
      ..scaleByDouble(scaleX, 1, 1, 1)
      ..translateByDouble(-center.dx, -center.dy, 0, 1);
  }
}
