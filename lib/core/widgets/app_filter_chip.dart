import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_palette.dart';
import '../../app/theme/app_text_styles.dart';

/// Figma filter tab.
///
/// Light selected: brand100 fill, white label.
/// Dark selected: Gradient 600 (`#FFCB82` → `#FCE5C0`), black label.
/// Unselected: transparent fill, 1px grey200 border, Body 2 grey600 label.
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.expand = false,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  /// When true, the chip fills its parent width and centers the label
  /// (equal-width wrap tiles). When false, width hugs the text.
  final bool expand;

  static const height = 40.0;
  static const borderRadius = 16.0;
  static const chipGap = 8.0;
  static const horizontalPadding = 16.0;
  static const verticalPadding = 8.0;
  static const borderWidth = 1.0;

  static const unselectedBackgroundLight = Colors.transparent;
  static const unselectedBorderLight = AppColors.grey200;
  static const unselectedTextLight = AppColors.grey600;

  /// Dark idle tab: light label + mid-grey outline so it reads as a button
  /// on the Grey 800 card instead of fading into it.
  static const unselectedBorderDark = AppColors.grey500;
  static const unselectedTextDark = AppColors.grey200;

  static const selectedBackgroundLight = AppColors.brand100;
  static const selectedTextLight = AppColors.white;
  static const selectedTextDark = AppPalette.primaryButtonTextColor;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isSelected) {
      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: _ChipFace(
          height: height,
          horizontalPadding: expand ? 8 : horizontalPadding,
          verticalPadding: verticalPadding,
          borderRadius: borderRadius,
          expand: expand,
          decoration: BoxDecoration(
            color: isDark ? null : selectedBackgroundLight,
            gradient: isDark ? AppPalette.gradient600 : null,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            textAlign: expand ? TextAlign.center : TextAlign.start,
            textHeightBehavior: _textHeightBehavior,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1,
              letterSpacing: 0,
              color: isDark ? selectedTextDark : selectedTextLight,
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: _ChipFace(
        height: height,
        horizontalPadding: expand ? 8 : horizontalPadding,
        verticalPadding: verticalPadding,
        borderRadius: borderRadius,
        expand: expand,
        decoration: BoxDecoration(
          color: unselectedBackgroundLight,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: isDark ? unselectedBorderDark : unselectedBorderLight,
            width: borderWidth,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          textAlign: expand ? TextAlign.center : TextAlign.start,
          textHeightBehavior: _textHeightBehavior,
          style: AppTextStyles.body2.copyWith(
            color: isDark ? unselectedTextDark : unselectedTextLight,
          ),
        ),
      ),
    );
  }
}

class _ChipFace extends StatelessWidget {
  const _ChipFace({
    required this.height,
    required this.horizontalPadding,
    required this.verticalPadding,
    required this.borderRadius,
    required this.decoration,
    required this.child,
    this.expand = false,
  });

  final double height;
  final double horizontalPadding;
  final double verticalPadding;
  final double borderRadius;
  final BoxDecoration decoration;
  final Widget child;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: expand ? double.infinity : null,
      child: DecoratedBox(
        decoration: decoration,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: verticalPadding,
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (expand)
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: child,
                  ),
                )
              else
                child,
            ],
          ),
        ),
      ),
    );
  }
}
