import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../features/auth/presentation/theme/auth_theme.dart';
import 'common_effect_surface.dart';

/// Full-width / pill CTA with Figma **Common** face (dark).
///
/// Reference: filter **Сбросить**. Reuse for other secondary dark buttons.
class CommonEffectButton extends StatelessWidget {
  const CommonEffectButton({
    super.key,
    required this.label,
    this.onPressed,
    this.enabled = true,
    this.height = AuthTheme.primaryButtonHeight,
    this.radius = 100,
    this.fontSize = 18,
    this.fontWeight = FontWeight.w500,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool enabled;
  final double height;
  final double radius;
  final double fontSize;
  final FontWeight fontWeight;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canTap = enabled && onPressed != null;

    final labelStyle = TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: 0,
      height: 1,
      color: isDark
          ? AppColors.white
          : (canTap ? AppColors.black : AppColors.grey500),
    );

    return CommonEffectSurface(
      width: fullWidth ? double.infinity : null,
      height: height,
      borderRadius: radius,
      enabled: canTap,
      onTap: canTap ? onPressed : null,
      tintChildInDark: true,
      lightDecoration: BoxDecoration(
        color: canTap ? AppColors.white : AppColors.grey200,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.grey200),
        boxShadow: canTap ? AuthTheme.commonEffectShadows : null,
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: labelStyle,
      ),
    );
  }
}
