import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.surfaceElevated,
    required this.title,
    required this.body,
    required this.subtitle,
    required this.muted,
    required this.accent,
    required this.price,
    required this.divider,
    required this.chipBackground,
    required this.chipSelectedBackground,
    required this.backIcon,
    required this.border,
    required this.fieldFill,
    required this.onAccent,
    required this.headerIconBackground,
    required this.headerIconColor,
    required this.fieldHint,
    required this.fieldIcon,
    required this.categoryCardFill,
    required this.sectionHeaderFill,
    required this.categoryCardContent,
    required this.sectionArrow,
  });

  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color surfaceElevated;
  final Color title;
  final Color body;
  final Color subtitle;
  final Color muted;
  final Color accent;
  final Color price;
  final Color divider;
  final Color chipBackground;
  final Color chipSelectedBackground;
  final Color backIcon;
  final Color border;
  final Color fieldFill;
  final Color onAccent;
  final Color headerIconBackground;
  final Color headerIconColor;
  final Color fieldHint;
  final Color fieldIcon;
  final Color categoryCardFill;
  final Color sectionHeaderFill;
  final Color categoryCardContent;
  final Color sectionArrow;

  static const light = AppPalette(
    background: AppColors.grey100,
    surface: AppColors.white,
    surfaceMuted: AppColors.grey100,
    surfaceElevated: AppColors.grey100,
    title: AppColors.black,
    body: AppColors.grey700,
    subtitle: AppColors.grey700,
    muted: AppColors.grey700,
    accent: AppColors.brand100,
    price: AppColors.brand100,
    divider: AppColors.grey200,
    chipBackground: AppColors.grey100,
    chipSelectedBackground: AppColors.white,
    backIcon: AppColors.black,
    border: AppColors.grey200,
    fieldFill: AppColors.white,
    onAccent: AppColors.white,
    headerIconBackground: AppColors.white,
    headerIconColor: AppColors.grey1000,
    fieldHint: AppColors.grey500,
    fieldIcon: AppColors.grey600,
    categoryCardFill: AppColors.white,
    sectionHeaderFill: Colors.transparent,
    categoryCardContent: AppColors.grey1000,
    sectionArrow: AppColors.grey700,
  );

  static const dark = AppPalette(
    background: AppColors.grey900,
    /// Figma Grey 800 `#4C4C4C` — cards, chips, text fields, widget surfaces.
    surface: AppColors.grey800,
    surfaceMuted: AppColors.grey800,
    surfaceElevated: AppColors.grey800,
    title: AppColors.white,
    /// Secondary text. Figma had Grey 600 `#7F7F7F`, but on Grey 800 cards that
    /// is ~1.9:1 contrast and labels / idle buttons read as dark smudges.
    /// Grey 400 `#B3B3B3` keeps the hierarchy and stays readable.
    body: AppColors.grey400,
    subtitle: AppColors.grey400,
    muted: AppColors.grey400,
    accent: AppColors.brand100,
    price: AppColors.brand100,
    divider: AppColors.grey900,
    chipBackground: AppColors.grey800,
    chipSelectedBackground: AppColors.grey800,
    backIcon: AppColors.white,
    border: AppColors.grey900,
    fieldFill: AppColors.grey800,
    onAccent: AppColors.white,
    headerIconBackground: AppColors.grey800,
    headerIconColor: AppColors.white,
    fieldHint: AppColors.grey500, // Figma Grey 500 `#999999` — Body 1 hints
    fieldIcon: AppColors.grey500,
    categoryCardFill: AppColors.grey800,
    sectionHeaderFill: Colors.transparent,
    categoryCardContent: AppColors.white,
    sectionArrow: AppColors.white,
  );

  /// Figma Gradient/Gradient 600 — linear `#FFCB82` → `#FCE5C0`.
  static const gradient600Start = Color(0xFFFFCB82);
  static const gradient600End = Color(0xFFFCE5C0);

  /// @deprecated Prefer [gradient600Start] — same Figma stop.
  static const primaryButtonGradientStart = gradient600Start;
  /// @deprecated Prefer [gradient600End] — same Figma stop.
  static const primaryButtonGradientEnd = gradient600End;

  /// Text/icon color on dark-mode Gradient 600 surfaces.
  static const primaryButtonTextColor = Colors.black;

  static const gradient600 = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      gradient600Start,
      gradient600End,
    ],
  );

  /// Alias of [gradient600] (Figma Gradient/Gradient 600).
  static const primaryButtonGradient = gradient600;

  static const pillButtonGradient = gradient600;

  static const homeLinearButtonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFFFFCB82),
      Color(0xFFFFFFFF),
    ],
  );

  static BoxDecoration primaryButtonDecoration({required double radius}) {
    return BoxDecoration(
      gradient: gradient600,
      borderRadius: BorderRadius.circular(radius),
    );
  }

  BoxDecoration pillButtonDecoration({
    required double radius,
    required bool isDark,
    Color? lightBackground,
    bool useGradient = false,
  }) {
    if (useGradient) {
      return AppPalette.primaryButtonDecoration(radius: radius);
    }

    if (isDark) {
      return BoxDecoration(
        color: accent,
        borderRadius: BorderRadius.circular(radius),
      );
    }

    return BoxDecoration(
      color: lightBackground ?? title,
      borderRadius: BorderRadius.circular(radius),
    );
  }

  Color pillButtonTextColor({
    required bool isDark,
    Color? lightColor,
    bool useGradient = false,
  }) {
    if (useGradient) {
      return primaryButtonTextColor;
    }

    if (isDark) {
      return onAccent;
    }

    return lightColor ?? onAccent;
  }

  Color pillButtonArrowColor({
    required bool isDark,
    Color? lightColor,
    bool useGradient = false,
  }) {
    if (useGradient) {
      return primaryButtonTextColor;
    }

    if (isDark) {
      return onAccent;
    }

    return lightColor ?? onAccent;
  }

  BoxDecoration homePillButtonDecoration({
    required double radius,
    required bool isDark,
  }) {
    if (isDark) {
      return BoxDecoration(
        gradient: homeLinearButtonGradient,
        borderRadius: BorderRadius.circular(radius),
      );
    }

    return BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(radius),
    );
  }

  Color homePillButtonForeground({required bool isDark}) {
    if (isDark) {
      return primaryButtonTextColor;
    }

    return title;
  }

  BoxDecoration cardDecoration({
    double radius = 16,
    bool withShadow = true,
  }) {
    return BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(radius),
      border: background == dark.background ? Border.all(color: border) : null,
      boxShadow: withShadow && background == light.background
          ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ]
          : null,
    );
  }

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? surfaceElevated,
    Color? title,
    Color? body,
    Color? subtitle,
    Color? muted,
    Color? accent,
    Color? price,
    Color? divider,
    Color? chipBackground,
    Color? chipSelectedBackground,
    Color? backIcon,
    Color? border,
    Color? fieldFill,
    Color? onAccent,
    Color? headerIconBackground,
    Color? headerIconColor,
    Color? fieldHint,
    Color? fieldIcon,
    Color? categoryCardFill,
    Color? sectionHeaderFill,
    Color? categoryCardContent,
    Color? sectionArrow,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      title: title ?? this.title,
      body: body ?? this.body,
      subtitle: subtitle ?? this.subtitle,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      price: price ?? this.price,
      divider: divider ?? this.divider,
      chipBackground: chipBackground ?? this.chipBackground,
      chipSelectedBackground:
          chipSelectedBackground ?? this.chipSelectedBackground,
      backIcon: backIcon ?? this.backIcon,
      border: border ?? this.border,
      fieldFill: fieldFill ?? this.fieldFill,
      onAccent: onAccent ?? this.onAccent,
      headerIconBackground:
          headerIconBackground ?? this.headerIconBackground,
      headerIconColor: headerIconColor ?? this.headerIconColor,
      fieldHint: fieldHint ?? this.fieldHint,
      fieldIcon: fieldIcon ?? this.fieldIcon,
      categoryCardFill: categoryCardFill ?? this.categoryCardFill,
      sectionHeaderFill: sectionHeaderFill ?? this.sectionHeaderFill,
      categoryCardContent:
          categoryCardContent ?? this.categoryCardContent,
      sectionArrow: sectionArrow ?? this.sectionArrow,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      surfaceElevated:
          Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      title: Color.lerp(title, other.title, t)!,
      body: Color.lerp(body, other.body, t)!,
      subtitle: Color.lerp(subtitle, other.subtitle, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      price: Color.lerp(price, other.price, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      chipBackground: Color.lerp(chipBackground, other.chipBackground, t)!,
      chipSelectedBackground: Color.lerp(
        chipSelectedBackground,
        other.chipSelectedBackground,
        t,
      )!,
      backIcon: Color.lerp(backIcon, other.backIcon, t)!,
      border: Color.lerp(border, other.border, t)!,
      fieldFill: Color.lerp(fieldFill, other.fieldFill, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      headerIconBackground:
          Color.lerp(headerIconBackground, other.headerIconBackground, t)!,
      headerIconColor:
          Color.lerp(headerIconColor, other.headerIconColor, t)!,
      fieldHint: Color.lerp(fieldHint, other.fieldHint, t)!,
      fieldIcon: Color.lerp(fieldIcon, other.fieldIcon, t)!,
      categoryCardFill:
          Color.lerp(categoryCardFill, other.categoryCardFill, t)!,
      sectionHeaderFill:
          Color.lerp(sectionHeaderFill, other.sectionHeaderFill, t)!,
      categoryCardContent:
          Color.lerp(categoryCardContent, other.categoryCardContent, t)!,
      sectionArrow: Color.lerp(sectionArrow, other.sectionArrow, t)!,
    );
  }
}

extension AppPaletteX on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;

  /// Transparent in dark mode so [AppDarkPageBackdrop] / [AppDarkPageShell]
  /// show through. Page shells stay opaque for swipe-back.
  Color get scaffoldFill {
    if (Theme.of(this).brightness == Brightness.dark) {
      return Colors.transparent;
    }
    return palette.background;
  }
}
