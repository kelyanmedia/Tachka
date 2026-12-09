import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/common_effect_surface.dart';
import '../theme/auth_theme.dart';

/// Secondary L — white fill + shadow in light; Common effect in dark.
class AuthSecondaryButton extends StatelessWidget {
  const AuthSecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final isDark = AuthTheme.isDark(context);
    final radius = AuthTheme.primaryButtonRadius;

    final labelStyle = AppTextStyles.button.copyWith(
      fontFamily: Theme.of(context).platform == TargetPlatform.iOS
          ? '.SF Pro Text'
          : null,
      color: isDark
          ? (enabled ? AppColors.white : AppColors.grey500)
          : (enabled ? AppColors.black : AppColors.grey500),
    );

    return Align(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AuthTheme.primaryButtonMaxWidth,
          minHeight: AuthTheme.primaryButtonMinHeight,
        ),
        child: CommonEffectSurface(
          width: double.infinity,
          height: AuthTheme.primaryButtonHeight,
          borderRadius: radius,
          enabled: enabled,
          onTap: onPressed,
          tintChildInDark: true,
          lightDecoration: BoxDecoration(
            color: enabled ? AppColors.white : AppColors.grey200,
            borderRadius: BorderRadius.circular(radius),
            boxShadow: enabled ? const [AuthTheme.secondaryButtonShadow] : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: labelStyle,
          ),
        ),
      ),
    );
  }
}
