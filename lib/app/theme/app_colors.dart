import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // --- UI kit tokens ---
  static const Color brand100 = Color(0xFFC09360);
  static const Color brand200 = Color(0xFFA9906D);
  static const Color brand300 = Color(0xFFA1988F);

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  static const Color grey100 = Color(0xFFF2F2F2);
  static const Color grey200 = Color(0xFFE6E6E6);
  static const Color grey300 = Color(0xFFCCCCCC);
  static const Color grey400 = Color(0xFFB3B3B3);
  static const Color grey500 = Color(0xFF999999);
  static const Color grey600 = Color(0xFF7F7F7F);
  static const Color grey700 = Color(0xFF666666);
  static const Color grey800 = Color(0xFF4C4C4C);
  static const Color grey900 = Color(0xFF333333);
  static const Color grey1000 = Color(0xFF1A1A1A);

  static const Color success100 = Color(0xFFCFF2DC);
  static const Color success200 = Color(0xFF2BA057);

  // --- Semantic (mapped to kit) ---
  static const Color lightPrimary = brand100;
  static const Color lightBackground = grey100;
  static const Color lightSurface = grey100;
  static const Color lightText = grey1000;
  static const Color lightTextSecondary = grey700;
  static const Color lightBorder = grey200;

  static const Color darkPrimary = brand100;
  static const Color darkBackground = grey900;
  static const Color darkSurface = grey800;
  static const Color darkText = white;
  static const Color darkTextSecondary = grey400;
  static const Color darkBorder = grey900;

  static const Color success = success200;
  // Not in the kit — keep for errors / system states.
  static const Color error = Color(0xFFD32F2F);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);

  // Auth
  static const Color authBackground = lightBackground;
  static const Color authAccent = brand200;
  static const Color authFieldFill = white;
  static const Color authFieldFillDark = grey800;
  static const Color authFieldBorderDark = grey1000;
  static const Color authLanguageChipFillDark = grey800;
  static const Color authFieldTextDark = white;
  static const Color authHint = grey400;
  static const Color authHintDark = grey500;
  static const Color authLabelDark = grey300;
  static const Color authFooterTextDark = grey800;
  static const Color authButtonTextDark = white;

  static const Color authButtonDisabledLight = grey300;
  /// Figma auth enter (empty fields) — Grey/Grey 800 `#4C4C4C`.
  static const Color authButtonDisabledDark = grey800;
  static const authPrimaryGradientStart = Color(0xFF040404);
  static const authPrimaryGradientEnd = Color(0xFF352920);
  static const authPrimaryGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      authPrimaryGradientStart,
      authPrimaryGradientEnd,
    ],
  );
  static const authButtonGradientLightStart = authPrimaryGradientStart;
  static const authButtonGradientLightEnd = authPrimaryGradientEnd;
  static const authButtonGradientDarkStart = authPrimaryGradientStart;
  static const authButtonGradientDarkEnd = authPrimaryGradientEnd;
  static const authButtonTextLight = white;
}
