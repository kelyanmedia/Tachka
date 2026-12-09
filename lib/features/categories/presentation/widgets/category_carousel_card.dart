import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../home/presentation/models/home_models.dart';
import '../extensions/category_display.dart';
import 'category_card_image_panel.dart';

class CategoryCarouselCard extends StatelessWidget {
  const CategoryCarouselCard({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final HomeCategoryItem category;
  final bool isSelected;
  final VoidCallback onTap;

  static const width = 120.0;
  static const height = 110.0;
  static const borderRadius = 16.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  Color _contentColor(AppPalette palette, bool isDark) {
    if (!isSelected) {
      return isDark ? palette.body : AppColors.grey600;
    }
    return isDark ? palette.onAccent : palette.accent;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final contentColor = _contentColor(palette, isDark);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: palette.categoryCardFill,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              category.displayLabel(context),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textHeightBehavior: _textHeightBehavior,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                letterSpacing: 0,
                height: 1,
                color: contentColor,
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: CategoryCardImagePanel(
                category: category,
                coverRadius: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
