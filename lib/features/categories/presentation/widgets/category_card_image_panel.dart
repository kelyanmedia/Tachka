import 'package:flutter/material.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../home/presentation/models/home_models.dart';
import '../../../home/presentation/widgets/product_image_backdrop.dart';
import 'category_image.dart';

class CategoryCardImagePanel extends StatelessWidget {
  const CategoryCardImagePanel({
    super.key,
    required this.category,
    this.imageHeight,
    this.coverRadius = 12.0,
  });

  final HomeCategoryItem category;
  final double? imageHeight;
  final double coverRadius;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final panel = ClipRRect(
      borderRadius: BorderRadius.circular(coverRadius),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final side = constraints.biggest.shortestSide;
          final logoSize = side > 0 ? side * 0.85 : 96.0;

          return ProductImageBackdrop(
            backgroundColor:
                isDark ? const Color(0xFF0F0F0F) : palette.surfaceMuted,
            logoSize: logoSize,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: CategoryImage(
                category: category,
                width: constraints.maxWidth - 8,
                height: constraints.maxHeight - 8,
                fit: BoxFit.contain,
              ),
            ),
          );
        },
      ),
    );

    if (imageHeight != null) {
      return SizedBox(
        height: imageHeight,
        width: double.infinity,
        child: panel,
      );
    }

    return SizedBox.expand(child: panel);
  }
}
