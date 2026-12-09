import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

abstract final class OnboardingTheme {
  static bool isDark(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  static Color scaffoldBackground(BuildContext context) {
    return isDark(context) ? AppColors.grey1000 : AppColors.white;
  }

  static Color bottomSheetColor(BuildContext context) {
    return isDark(context) ? AppColors.grey900 : AppColors.white;
  }

  static const sheetDesignWidth = 440.0;
  static const sheetHeight = 415.0;
  static const sheetTopRadius = 40.0;
  static const sheetPadding = EdgeInsets.fromLTRB(24, 48, 24, 48);

  static Color titleColor(BuildContext context) {
    return isDark(context) ? AppColors.white : AppColors.black;
  }

  static Color subtitleColor(BuildContext context) {
    return isDark(context) ? AppColors.grey300 : AppColors.grey600;
  }

  static Color indicatorActive(BuildContext context) {
    return isDark(context) ? AppColors.white : AppColors.black;
  }

  static Color indicatorInactive(BuildContext context) {
    return isDark(context) ? AppColors.grey800 : AppColors.grey200;
  }

  static const secondaryButtonHeight = 56.0;
  static const secondaryButtonMinHeight = 48.0;
  static const secondaryButtonMaxWidth = 420.0;
  /// Pill — Figma Secondary / Common Effect.
  static const secondaryButtonRadius = 100.0;
  static const secondaryButtonPadding = EdgeInsets.fromLTRB(16, 10, 16, 10);

  static const secondaryButtonShadow = BoxShadow(
    color: Color(0x0A000000),
    offset: Offset(0, 2),
    blurRadius: 8.2,
    spreadRadius: 0,
  );

  static Color primaryButtonText(BuildContext context) {
    return isDark(context) ? AppColors.white : AppColors.black;
  }

  static Color secondaryButtonFill(BuildContext context) {
    if (isDark(context)) {
      return AppColors.black.withValues(alpha: 0.10);
    }
    return AppColors.white;
  }

  /// Welcome guest CTA — dark Secondary L fill (Opacity 10).
  static Color darkSecondaryButtonFill() {
    return AppColors.black.withValues(alpha: 0.10);
  }

  static Color? welcomeRegisterButtonFill(BuildContext context) {
    return AppColors.brand100;
  }

  static LinearGradient? welcomeRegisterButtonGradientOrNull(
    BuildContext context,
  ) {
    return null;
  }

  static Color welcomeRegisterButtonText(BuildContext context) {
    return AppColors.white;
  }

  static Color welcomeGuestButtonText(BuildContext context) {
    return AppColors.white;
  }

  static const languageChipHeight = 40.0;
  static const languageChipRadius = 16.0;
  static const languageChipPadding = EdgeInsets.fromLTRB(16, 8, 16, 8);
  static const languageChipGap = 8.0;
  static const languageChipFlagWidth = 22.0;
  static const languageChipFlagHeight = 16.0;
  static const languageChipFlagRadius = 4.0;

  static Color languageChipFill(
    BuildContext context, {
    bool forceLightAppearance = false,
  }) {
    if (forceLightAppearance) return AppColors.white;
    return isDark(context) ? AppColors.black : AppColors.white;
  }

  static Color languageChipText(
    BuildContext context, {
    bool forceLightAppearance = false,
  }) {
    if (forceLightAppearance) return AppColors.black;
    return isDark(context) ? AppColors.white : AppColors.grey1000;
  }

  static Color languageChipIcon(
    BuildContext context, {
    bool forceLightAppearance = false,
  }) {
    if (forceLightAppearance) {
      return AppColors.grey1000.withValues(alpha: 0.85);
    }
    return isDark(context) ? AppColors.brand300 : AppColors.grey1000.withValues(alpha: 0.85);
  }
}
