import 'package:flutter/material.dart';

import '../../../home/presentation/models/home_models.dart';
import 'category_image.dart';

class CategoryCardIcon extends StatelessWidget {
  const CategoryCardIcon({
    super.key,
    required this.category,
    this.color,
  });

  final HomeCategoryItem category;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return CategoryImage(
      category: category,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.contain,
      applyDarkTint: color == null,
    );
  }
}
