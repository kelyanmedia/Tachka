import 'package:flutter/material.dart';

import '../../../../app/theme/app_primary_button.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../theme/auth_theme.dart';

/// Auth primary CTA.
///
/// Dark enabled: Figma **Gradient 600** + black label.
/// Light enabled: Brand 100 + white label.
/// Disabled: solid kit disabled fill + grey label.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.enabled,
    this.onPressed,
  });

  final String label;
  final bool enabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final fontSize = AppTextStyles.button.fontSize ?? 18;
    final fontWeight = AppTextStyles.button.fontWeight ?? FontWeight.w500;

    return Align(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AuthTheme.primaryButtonMaxWidth,
          minHeight: AuthTheme.primaryButtonMinHeight,
        ),
        child: AppPrimaryButton(
          label: label,
          enabled: enabled,
          onPressed: enabled ? onPressed : null,
          height: AuthTheme.primaryButtonHeight,
          radius: AuthTheme.primaryButtonRadius,
          padding: AuthTheme.primaryButtonPadding,
          fontSize: fontSize,
          fontWeight: fontWeight,
          foregroundColor: enabled
              ? AuthTheme.buttonEnabledTextColor(context)
              : AuthTheme.buttonDisabledTextColor(context),
        ),
      ),
    );
  }
}
