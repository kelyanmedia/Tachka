import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/common_effect_surface.dart';
import '../../../../core/widgets/section_arrow_icon.dart';
import '../../../auth/presentation/theme/auth_theme.dart';

class HomePillButton extends StatelessWidget {
  const HomePillButton({
    super.key,
    required this.label,
    this.onTap,
    this.width = 140,
    this.height = 36,
    this.borderRadius,
    this.fontSize = 17,
    this.arrowSize = SectionArrowIcon.defaultSize,
    this.arrowSpacing = 6,
    this.padding,
    this.backgroundColor,
    this.foregroundColor,
    this.useButtonSLabel = false,
    this.useSecondaryGradientStyle = false,
  });

  final String label;
  final VoidCallback? onTap;
  final double width;
  final double height;
  final double? borderRadius;
  final double fontSize;
  final double arrowSize;
  final double arrowSpacing;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool useButtonSLabel;
  final bool useSecondaryGradientStyle;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = borderRadius ?? height / 2;
    final useDarkCommon =
        isDark && !useSecondaryGradientStyle && backgroundColor == null;

    final resolvedForeground = foregroundColor ??
        (useSecondaryGradientStyle
            ? AppColors.black
            : useDarkCommon
                ? AppColors.white
                : palette.homePillButtonForeground(isDark: isDark));

    final labelStyle = useButtonSLabel || useSecondaryGradientStyle
        ? AppTextStyles.buttonS.copyWith(color: resolvedForeground)
        : TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w400,
            letterSpacing: 0,
            height: 1,
            color: resolvedForeground,
          );

    final content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            textHeightBehavior: _textHeightBehavior,
            style: labelStyle,
          ),
        ),
        SizedBox(width: arrowSpacing),
        SectionArrowIcon(
          size: arrowSize,
          color: resolvedForeground,
        ),
      ],
    );

    // Figma dark secondary pill — Common Effect (blog «Посмотреть»).
    if (useDarkCommon) {
      return CommonEffectSurface(
        width: width,
        height: height,
        borderRadius: radius,
        padding: padding ?? const EdgeInsets.symmetric(horizontal: 12),
        onTap: onTap,
        tintChildInDark: false,
        child: content,
      );
    }

    final BoxDecoration decoration;
    if (useSecondaryGradientStyle) {
      decoration = BoxDecoration(
        gradient: AuthTheme.commonEffectGradient(width: width, height: height),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [AuthTheme.secondaryButtonShadow],
      );
    } else if (backgroundColor != null) {
      decoration = BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(radius),
      );
    } else {
      decoration = palette.homePillButtonDecoration(
        radius: radius,
        isDark: isDark,
      );
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: width,
        height: height,
        clipBehavior: Clip.none,
        decoration: decoration,
        padding: padding ?? const EdgeInsets.symmetric(horizontal: 12),
        child: content,
      ),
    );
  }
}
