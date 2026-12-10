import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_palette.dart';

abstract final class AppBottomSheetTheme {
  static const borderRadius = 32.0;
  static const closeButtonSize = 40.0;
  static const closeIconSize = 20.0;

  static const closeButtonColor = Color(0xFF1F1E1E);
  static const closeIconColor = Color(0xFF34312D);
  static const mutedLabelColor = Color(0xFFA2A2A2);
  static const chipSelectedColor = AppColors.brand100;
  static const chipSelectedTextColor = AppColors.black;
  static const quantityIconColor = AppColors.grey800;
  static const quantityTextColor = AppColors.white;
  static const quantityBorderColor = Color(0x4D595959);

  static const darkSheetBackground = AppColors.grey900;
  static const darkCardBackground = AppColors.grey800;

  static bool isDark(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  static Color backgroundColor(BuildContext context) {
    if (isDark(context)) {
      return darkSheetBackground;
    }

    return AppColors.grey100;
  }

  static Color cardBackgroundColor(BuildContext context) {
    if (isDark(context)) {
      return darkCardBackground;
    }

    return Colors.white;
  }

  static Color fieldColor(BuildContext context) {
    if (isDark(context)) {
      return darkCardBackground;
    }

    return AppColors.grey100;
  }

  static BoxDecoration sheetDecoration(BuildContext context) {
    return BoxDecoration(
      color: backgroundColor(context),
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(borderRadius),
        topRight: Radius.circular(borderRadius),
      ),
    );
  }

  static Color labelColor(BuildContext context) {
    return isDark(context) ? mutedLabelColor : context.palette.subtitle;
  }

  static Color bodyTextColor(BuildContext context) {
    if (isDark(context)) {
      return context.palette.title;
    }

    return AppColors.grey1000;
  }

  static Color specDotColor(BuildContext context) {
    if (isDark(context)) {
      return context.palette.divider;
    }

    return const Color(0xFFD9D9D9);
  }

  static Color actionButtonBackground(BuildContext context) {
    if (isDark(context)) {
      return darkCardBackground;
    }

    return context.palette.surface.withValues(alpha: 0.9);
  }

  static BoxDecoration tabChipDecoration({
    required BuildContext context,
    required bool isSelected,
  }) {
    if (isSelected) {
      if (isDark(context)) {
        return BoxDecoration(
          gradient: AppPalette.gradient600,
          borderRadius: BorderRadius.circular(16),
        );
      }
      return BoxDecoration(
        color: AppColors.brand100,
        borderRadius: BorderRadius.circular(16),
      );
    }

    return BoxDecoration(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: isDark(context) ? AppColors.grey500 : AppColors.grey200,
        width: 1,
      ),
    );
  }

  static Color tabChipTextColor({
    required BuildContext context,
    required bool isSelected,
  }) {
    if (isSelected) {
      return isDark(context)
          ? AppPalette.primaryButtonTextColor
          : Colors.white;
    }

    return isDark(context) ? AppColors.grey200 : AppColors.grey600;
  }

  static Color reviewCardBorderColor(BuildContext context) {
    if (isDark(context)) {
      return context.palette.border;
    }

    return const Color(0x26A0A0A0);
  }

  static Color reviewAvatarBackground(BuildContext context) {
    return context.palette.surfaceMuted;
  }

  static Color reviewAvatarIconColor(BuildContext context) {
    return context.palette.subtitle;
  }

  static Color reviewPurchaseBadgeBackground(BuildContext context) {
    if (isDark(context)) {
      return const Color(0xFF1F3A28);
    }

    return const Color(0xFFEAF7EE);
  }

  static Color primaryButtonTextColor(BuildContext context) {
    if (isDark(context)) {
      return AppPalette.primaryButtonTextColor;
    }

    return Colors.white;
  }

  static BoxDecoration primaryButtonDecoration(
    BuildContext context, {
    required double radius,
    Color? lightBackground,
  }) {
    if (isDark(context)) {
      return AppPalette.primaryButtonDecoration(radius: radius);
    }

    return BoxDecoration(
      color: lightBackground ?? Colors.black,
      borderRadius: BorderRadius.circular(radius),
    );
  }

  static BoxDecoration volumeChipDecoration({
    required BuildContext context,
    required bool isSelected,
  }) {
    if (isSelected) {
      if (isDark(context)) {
        return BoxDecoration(
          gradient: AppPalette.gradient600,
          borderRadius: BorderRadius.circular(16),
        );
      }
      return BoxDecoration(
        color: AppColors.brand100,
        borderRadius: BorderRadius.circular(16),
      );
    }

    return BoxDecoration(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: AppColors.grey200,
        width: 1,
      ),
    );
  }

  static Color volumeChipTextColor({
    required BuildContext context,
    required bool isSelected,
  }) {
    if (isSelected) {
      return isDark(context)
          ? AppPalette.primaryButtonTextColor
          : Colors.white;
    }

    return isDark(context) ? context.palette.subtitle : AppColors.grey600;
  }

  static Widget closeButton(
    BuildContext context, {
    VoidCallback? onTap,
  }) {
    final dark = isDark(context);
    final backgroundColor = dark ? const Color(0xFF3A3A3A) : Colors.white;
    final iconColor = dark ? Colors.white : closeIconColor;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap ??
          () => Navigator.of(context, rootNavigator: true).maybePop(),
      child: Container(
        width: closeButtonSize,
        height: closeButtonSize,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
          boxShadow: dark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.close,
          size: closeIconSize,
          color: iconColor,
        ),
      ),
    );
  }

  static Widget primaryButton({
    required BuildContext context,
    required VoidCallback onTap,
    required Widget child,
    required double height,
    double radius = 12,
    Color? lightBackground,
  }) {
    final decoration = primaryButtonDecoration(
      context,
      radius: radius,
      lightBackground: lightBackground,
    );
    final textColor = primaryButtonTextColor(context);

    return SizedBox(
      height: height,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: Ink(
            decoration: decoration,
            child: IconTheme(
              data: IconThemeData(color: textColor),
              child: DefaultTextStyle(
                style: TextStyle(color: textColor),
                child: Center(child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
