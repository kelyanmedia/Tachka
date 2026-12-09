import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';
import 'auth_theme.dart';

abstract final class AuthInputStyles {
  static const double fieldHeight = 52;
  static const double borderRadius = 12;
  static const double horizontalPadding = 16;

  static TextStyle valueStyleFor(BuildContext context) {
    return TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: AuthTheme.fieldTextColor(context),
      height: 1.0,
    );
  }

  static TextStyle hintStyleFor(BuildContext context) {
    return AppTextStyles.body1.copyWith(
      fontFamily: Theme.of(context).platform == TargetPlatform.iOS
          ? '.SF Pro Text'
          : null,
      color: AuthTheme.hintColor(context),
    );
  }

  static TextStyle prefixStyleFor(BuildContext context) {
    return AppTextStyles.body1.copyWith(
      fontFamily: Theme.of(context).platform == TargetPlatform.iOS
          ? '.SF Pro Text'
          : null,
      color: AuthTheme.hintColor(context),
    );
  }

  /// Obscured password dots — Figma size 8.
  static TextStyle obscuredStyleFor(BuildContext context) {
    return TextStyle(
      fontSize: 8,
      fontWeight: FontWeight.w600,
      letterSpacing: 6,
      color: AuthTheme.fieldTextColor(context),
      height: 1.0,
    );
  }

  static BoxDecoration fieldDecoration(BuildContext context) {
    final isDark = AuthTheme.isDark(context);

    return BoxDecoration(
      color: AuthTheme.fieldFillColor(context),
      borderRadius: BorderRadius.circular(borderRadius),
      boxShadow: isDark
          ? null
          : [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
    );
  }

  static InputDecoration inputDecoration(
    BuildContext context, {
    String? hintText,
    Widget? suffixIcon,
    Widget? prefixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: hintStyleFor(context),
      filled: true,
      fillColor: Colors.transparent,
      hoverColor: Colors.transparent,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
      isDense: true,
      contentPadding: EdgeInsets.zero,
      suffixIcon: suffixIcon,
      prefixIcon: prefixIcon,
      prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
    );
  }
}
