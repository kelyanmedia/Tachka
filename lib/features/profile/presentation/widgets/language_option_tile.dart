import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/rect_country_flag.dart';
import '../../../../core/widgets/tap_area.dart';

class LanguageOptionTile extends StatelessWidget {
  const LanguageOptionTile({
    super.key,
    required this.label,
    required this.flagIsoCode,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String flagIsoCode;
  final bool isSelected;
  final VoidCallback onTap;

  static const cardRadius = 16.0;
  static const flagWidth = 29.0;
  static const flagHeight = 20.0;
  static const flagRadius = 4.0;
  static const horizontalPadding = 16.0;
  static const verticalPadding = 16.0;
  static const flagGap = 12.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Dark selected: Gradient 600 + black label (Figma).
    // Light selected: Brand 100 + white label.
    // Unselected: Grey 800 / white card + title color.
    final useDarkGradient = isDark && isSelected;
    final background = isSelected
        ? (isDark ? null : AppColors.brand100)
        : (isDark ? palette.chipBackground : AppColors.white);

    final textColor = isSelected
        ? (isDark ? AppPalette.primaryButtonTextColor : AppColors.white)
        : palette.title;

    return TapArea(
      onTap: onTap,
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(cardRadius),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: verticalPadding,
        ),
        decoration: BoxDecoration(
          color: background,
          gradient: useDarkGradient ? AppPalette.gradient600 : null,
          borderRadius: BorderRadius.circular(cardRadius),
        ),
        child: Row(
          children: [
            RectCountryFlag(
              isoCode: flagIsoCode,
              width: flagWidth,
              height: flagHeight,
              radius: flagRadius,
            ),
            const SizedBox(width: flagGap),
            Expanded(
              child: Text(
                label,
                textHeightBehavior: _textHeightBehavior,
                style: AppTextStyles.body1.copyWith(
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
