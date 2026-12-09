import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_palette.dart';

/// UI kit typography. Weights: Semibold = w600, Medium = w500, Regular = w400.
/// Font family is the platform default until the kit names one.
class AppTextStyles {
  AppTextStyles._();

  static const TextStyle h1 = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w600,
    height: 28 / 34,
    letterSpacing: 34 * -0.02,
  );

  static const TextStyle h2 = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w600,
    height: 28 / 30,
    letterSpacing: 30 * -0.02,
  );

  static const TextStyle h3 = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w600,
    height: 30 / 26,
    letterSpacing: 0,
  );

  static const TextStyle h4 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 22 * -0.02,
  );

  static const TextStyle h6 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static const TextStyle h7 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  /// Product name.
  static const TextStyle subtitle1 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
  );

  /// Section heading.
  static const TextStyle subtitle2 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
  );

  static const TextStyle button = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    height: 1.15,
    letterSpacing: 0,
  );

  static const TextStyle buttonS = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.4,
    letterSpacing: 16 * -0.04,
  );

  /// Search, labels, forms.
  /// Dark fill: Figma Grey “300” `#7F7F7F` via [AppPalette.body] / [AppColors.grey600].
  static const TextStyle body1 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.4,
    letterSpacing: 16 * -0.02,
  );

  /// Body 1 with theme body color (dark = `#7F7F7F`).
  static TextStyle body1On(BuildContext context) {
    return body1.copyWith(color: context.palette.body);
  }

  /// Product descriptions, cards.
  static const TextStyle body2 = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.4,
    letterSpacing: 15 * -0.02,
  );

  /// Meta information.
  static const TextStyle caption = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// Text field titles / labels.
  /// Dark: Caption + Grey 300 `#CCCCCC`. Light: Caption + Brand 300.
  static TextStyle fieldLabelOn(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return caption.copyWith(
      height: 1,
      color: isDark ? AppColors.grey300 : AppColors.brand300,
    );
  }

  /// Old prices, badges.
  static const TextStyle captionS = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1,
    letterSpacing: 12 * -0.02,
  );

  // Material TextTheme aliases
  static const TextStyle headlineLarge = h1;
  static const TextStyle headlineMedium = h2;
  static const TextStyle headlineSmall = h3;
  static const TextStyle bodyLarge = body1;
  static const TextStyle bodyMedium = body2;
  static const TextStyle bodySmall = captionS;
}
