import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/widgets/product_grid_layout.dart';
import '../models/home_models.dart';
import '../providers/home_products_provider.dart';
import '../theme/home_layout.dart';
import 'home_product_card.dart';
import 'home_edge_to_edge_list.dart';
import 'home_section_header.dart';

class HomeProductSection extends StatelessWidget {
  const HomeProductSection({
    super.key,
    required this.titleKey,
    required this.products,
    required this.filter,
  });

  final String titleKey;
  final List<HomeProductItem> products;
  final HomeProductSectionFilter filter;

  static const sectionHeight = HomeProductCard.totalHeight;

  @override
  Widget build(BuildContext context) {
    final cardSpacing = ProductGridLayout.spacing(context);

    return Column(
      children: [
        HomeSectionHeader(
          titleKey: titleKey,
          onTap: () => context.push(RouteNames.productFeedPath(filter.name)),
        ),
        const SizedBox(height: HomeLayout.headerToContentSpacing),
        HomeEdgeToEdgeList(
          height: sectionHeight,
          itemCount: products.length,
          separatorBuilder: (context, index) => SizedBox(width: cardSpacing),
          itemBuilder: (context, index) {
            return HomeProductCard(product: products[index]);
          },
        ),
      ],
    );
  }
}
