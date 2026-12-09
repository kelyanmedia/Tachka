import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/common_effect_button.dart';
import '../theme/onboarding_theme.dart';

enum OnboardingButtonVariant {
  /// Secondary L — sheet «Далее» (Common Effect in dark).
  primary,

  /// Primary L — welcome «Sign up».
  welcomeRegister,

  /// Dark Secondary L — welcome guest CTA (always Common on dark welcome).
  welcomeGuest,
}

class OnboardingButton extends StatelessWidget {
  const OnboardingButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = OnboardingButtonVariant.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final OnboardingButtonVariant variant;

  double get _height => OnboardingTheme.secondaryButtonHeight;

  double get _radius => OnboardingTheme.secondaryButtonRadius;

  TextStyle _labelStyle(BuildContext context, Color color) {
    return AppTextStyles.button.copyWith(
      fontFamily: Theme.of(context).platform == TargetPlatform.iOS
          ? '.SF Pro Text'
          : null,
      color: color,
    );
  }

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final fontSize = AppTextStyles.button.fontSize ?? 18;
    final fontWeight = AppTextStyles.button.fontWeight ?? FontWeight.w500;

    final Widget button = switch (variant) {
      OnboardingButtonVariant.primary => CommonEffectButton(
          label: label,
          onPressed: onPressed,
          enabled: enabled,
          height: _height,
          radius: _radius,
          fontSize: fontSize,
          fontWeight: fontWeight,
        ),
      OnboardingButtonVariant.welcomeRegister => _solidButton(
          context,
          enabled: enabled,
          decoration: BoxDecoration(
            color: enabled
                ? OnboardingTheme.welcomeRegisterButtonFill(context)
                : (OnboardingTheme.isDark(context)
                    ? AppColors.authButtonDisabledDark
                    : AppColors.authButtonDisabledLight),
            borderRadius: BorderRadius.circular(_radius),
            gradient: enabled
                ? OnboardingTheme.welcomeRegisterButtonGradientOrNull(context)
                : null,
            boxShadow: enabled
                ? const [OnboardingTheme.secondaryButtonShadow]
                : null,
          ),
          textColor: enabled
              ? OnboardingTheme.welcomeRegisterButtonText(context)
              : AppColors.white,
        ),
      // Welcome page is always dark — force dark Common Effect.
      OnboardingButtonVariant.welcomeGuest => Theme(
          data: Theme.of(context).copyWith(
            brightness: Brightness.dark,
            colorScheme: Theme.of(context).colorScheme.copyWith(
              brightness: Brightness.dark,
            ),
          ),
          child: CommonEffectButton(
            label: label,
            onPressed: onPressed,
            enabled: enabled,
            height: _height,
            radius: _radius,
            fontSize: fontSize,
            fontWeight: fontWeight,
          ),
        ),
    };

    return Align(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: OnboardingTheme.secondaryButtonMaxWidth,
          minHeight: OnboardingTheme.secondaryButtonMinHeight,
        ),
        child: button,
      ),
    );
  }

  Widget _solidButton(
    BuildContext context, {
    required bool enabled,
    required BoxDecoration decoration,
    required Color textColor,
  }) {
    final radius = BorderRadius.circular(_radius);
    return Container(
      decoration: decoration,
      clipBehavior: Clip.none,
      child: Material(
        type: MaterialType.transparency,
        clipBehavior: Clip.none,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: SizedBox(
            height: _height,
            width: double.infinity,
            child: Padding(
              padding: OnboardingTheme.secondaryButtonPadding,
              child: Center(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: _labelStyle(context, textColor),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
