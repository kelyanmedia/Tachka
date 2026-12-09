import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/section_arrow_icon.dart';
import '../../../../core/widgets/tap_area.dart';

class ProfileSummaryCard extends StatelessWidget {
  const ProfileSummaryCard({
    super.key,
    required this.label,
    required this.value,
    this.backgroundColor,
    this.labelColor,
    this.valueColor,
    this.arrowColor,
    this.useLinearAccent = false,
    this.onTap,
  });

  factory ProfileSummaryCard.cart({
    Key? key,
    required String label,
    required String value,
    VoidCallback? onTap,
  }) {
    return ProfileSummaryCard(
      key: key,
      label: label,
      value: value,
      useLinearAccent: true,
      onTap: onTap,
    );
  }

  factory ProfileSummaryCard.favorites({
    Key? key,
    required String label,
    required String value,
    VoidCallback? onTap,
  }) {
    return ProfileSummaryCard(
      key: key,
      label: label,
      value: value,
      onTap: onTap,
    );
  }

  final String label;
  final String value;
  final Color? backgroundColor;
  final Color? labelColor;
  final Color? valueColor;
  final Color? arrowColor;
  final bool useLinearAccent;
  final VoidCallback? onTap;

  static const cardRadius = 16.0;
  static const horizontalPadding = 16.0;
  static const verticalPadding = 8.0;
  static const contentGap = 8.0;
  static const minHeight = 57.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderRadius = BorderRadius.circular(cardRadius);

    final BoxDecoration decoration;
    final Color resolvedLabelColor;
    final Color resolvedValueColor;

    if (useLinearAccent && isDark) {
      decoration = palette.homePillButtonDecoration(
        radius: cardRadius,
        isDark: true,
      );
      final foreground = palette.homePillButtonForeground(isDark: true);
      resolvedLabelColor = foreground.withValues(alpha: 0.85);
      resolvedValueColor = foreground;
    } else if (useLinearAccent) {
      decoration = BoxDecoration(
        color: backgroundColor ?? AppColors.brand100,
        borderRadius: borderRadius,
      );
      resolvedLabelColor =
          labelColor ?? Colors.white.withValues(alpha: 0.65);
      resolvedValueColor = valueColor ?? Colors.white;
    } else {
      decoration = BoxDecoration(
        color: backgroundColor ??
            (isDark ? palette.surfaceMuted : AppColors.grey100),
        borderRadius: borderRadius,
      );
      resolvedLabelColor =
          labelColor ?? (isDark ? palette.body : AppColors.grey500);
      resolvedValueColor =
          valueColor ?? (palette.title);
    }

    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: minHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: verticalPadding,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: _textHeightBehavior,
                    style: useLinearAccent
                        ? AppTextStyles.caption.copyWith(
                            height: 1,
                            color: resolvedLabelColor,
                          )
                        : TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0,
                            height: 1.1,
                            color: resolvedLabelColor,
                          ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: _textHeightBehavior,
                    style: useLinearAccent
                        ? AppTextStyles.body1.copyWith(
                            color: resolvedValueColor,
                          )
                        : TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0,
                            height: 1.1,
                            color: resolvedValueColor,
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: contentGap),
            SectionArrowIcon(
              color: arrowColor ?? resolvedValueColor,
            ),
          ],
        ),
      ),
    );

    if (useLinearAccent && isDark) {
      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          decoration: decoration,
          child: content,
        ),
      );
    }

    return TapArea(
      onTap: onTap,
      color: decoration.color ?? Colors.transparent,
      borderRadius: borderRadius,
      child: content,
    );
  }
}
