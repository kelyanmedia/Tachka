import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_colors.dart';
import 'app_palette.dart';
import 'app_text_styles.dart';
import 'theme_mode_notifier.dart';

final lightThemeProvider = Provider<ThemeData>((ref) {
  return ThemeData(
    brightness: Brightness.light,
    primaryColor: AppColors.lightPrimary,
    scaffoldBackgroundColor: AppPalette.light.background,
    extensions: const [AppPalette.light],
    pageTransitionsTheme: _iosPageTransitions,
    colorScheme: const ColorScheme.light(
      primary: AppColors.lightPrimary,
      secondary: AppColors.lightPrimary,
      surface: AppColors.lightSurface,
      error: AppColors.error,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      foregroundColor: AppColors.lightText,
      centerTitle: true,
      iconTheme: IconThemeData(color: AppColors.lightText),
      systemOverlayStyle: ThemeModeNotifier.lightOverlay,
    ),
    textTheme: _textTheme,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.lightSurface,
      hintStyle: AppTextStyles.body1.copyWith(
        color: AppPalette.light.fieldHint,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.lightBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.lightBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.lightPrimary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.lightPrimary,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.lightPrimary,
        side: const BorderSide(color: AppColors.lightPrimary),
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
    snackBarTheme: _snackBarTheme,
  );
});

// 3. Dark theme
final darkThemeProvider = Provider<ThemeData>((ref) {
  return ThemeData(
    brightness: Brightness.dark,
    primaryColor: AppColors.darkPrimary,
    // Transparent so [AppDarkPageBackdrop] / [AppDarkPageShell] show through.
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: Colors.transparent,
    extensions: const [AppPalette.dark],
    pageTransitionsTheme: _iosPageTransitions,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.darkPrimary,
      secondary: AppColors.darkPrimary,
      surface: AppColors.darkSurface,
      error: AppColors.error,
      onSurface: AppColors.darkText,
    ),
    // Figma: base icon color is white in dark mode.
    iconTheme: const IconThemeData(color: AppColors.white),
    primaryIconTheme: const IconThemeData(color: AppColors.white),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      foregroundColor: AppColors.darkText,
      centerTitle: true,
      iconTheme: IconThemeData(color: AppColors.white),
      actionsIconTheme: IconThemeData(color: AppColors.white),
      systemOverlayStyle: ThemeModeNotifier.darkOverlay,
    ),
    bottomAppBarTheme: const BottomAppBarThemeData(
      color: AppColors.darkSurface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: AppColors.darkSurface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    textTheme: _textTheme.apply(
      // Figma Body/Body 1 dark → Grey “300” `#7F7F7F` (token: grey600).
      bodyColor: AppColors.grey600,
      // Headings stay white in dark mode.
      displayColor: AppColors.white,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.darkSurface,
      hintStyle: AppTextStyles.body1.copyWith(
        color: AppPalette.dark.fieldHint,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.darkBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.darkBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.darkPrimary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.darkPrimary,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.darkPrimary,
        side: const BorderSide(color: AppColors.darkPrimary),
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
    snackBarTheme: _snackBarTheme,
  );
});

const _snackBarTheme = SnackBarThemeData(
  behavior: SnackBarBehavior.floating,
  insetPadding: EdgeInsets.fromLTRB(16, 0, 16, 110),
);

const _iosPageTransitions = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: CupertinoPageTransitionsBuilder(),
    TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
  },
);

const _textTheme = TextTheme(
  headlineLarge: AppTextStyles.h1,
  headlineMedium: AppTextStyles.h2,
  headlineSmall: AppTextStyles.h3,
  titleLarge: AppTextStyles.h4,
  titleMedium: AppTextStyles.subtitle2,
  titleSmall: AppTextStyles.h6,
  bodyLarge: AppTextStyles.body1,
  bodyMedium: AppTextStyles.body2,
  bodySmall: AppTextStyles.captionS,
  labelLarge: AppTextStyles.button,
  labelMedium: AppTextStyles.buttonS,
  labelSmall: AppTextStyles.captionS,
);