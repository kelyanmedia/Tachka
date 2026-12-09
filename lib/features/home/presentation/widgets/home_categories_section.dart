import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../categories/presentation/widgets/category_grid_card.dart';
import '../models/home_models.dart';
import '../theme/home_layout.dart';
import 'home_edge_to_edge_list.dart';
import 'home_section_header.dart';

class HomeCategoryCard extends StatelessWidget {
  const HomeCategoryCard({
    super.key,
    required this.category,
  });

  final HomeCategoryItem category;

  static const width = CategoryGridCard.designWidth;
  static const height = CategoryGridCard.designHeight;
  static const borderRadius = CategoryGridCard.borderRadius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CategoryGridCard(category: category),
    );
  }
}

class HomeCategoriesSection extends StatelessWidget {
  const HomeCategoriesSection({
    super.key,
    required this.categories,
  });

  final List<HomeCategoryItem> categories;

  static const topSpacing = 32.0;
  static const bottomSpacing = 24.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        HomeSectionHeader(
          titleKey: 'home.categories',
          onTap: () => context.go(RouteNames.catalog),
        ),
        const SizedBox(height: HomeLayout.headerToContentSpacing),
        HomeEdgeToEdgeList(
          height: HomeCategoryCard.height,
          itemCount: categories.length,
          separatorBuilder: (context, index) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            return HomeCategoryCard(category: categories[index]);
          },
        ),
      ],
    );
  }
}
