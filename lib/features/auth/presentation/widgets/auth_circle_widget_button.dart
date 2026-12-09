import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../theme/auth_theme.dart';
import 'circle_widget_surface.dart';

/// Figma «Circle widget» — 56×56, radius 24, Common effect fill + shadow.
/// Stretches to full width for text labels (e.g. registration success «Продолжить»).
class AuthCircleWidgetButton extends StatelessWidget {
  const AuthCircleWidgetButton({
    super.key,
    required this.label,
    this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;

    return Align(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AuthTheme.primaryButtonMaxWidth,
          minHeight: AuthTheme.primaryButtonMinHeight,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            const height = AuthTheme.primaryButtonHeight;

            return CircleWidgetSurface(
              width: width,
              height: height,
              enabled: enabled,
              onTap: onPressed,
              child: Center(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.button.copyWith(
                    fontFamily:
                        Theme.of(context).platform == TargetPlatform.iOS
                            ? '.SF Pro Text'
                            : null,
                    color: enabled ? AppColors.black : AppColors.white,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
