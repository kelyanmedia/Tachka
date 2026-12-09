import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/widgets/product_grid_layout.dart';
import '../providers/home_products_provider.dart';
import 'home_product_card.dart';
import 'home_section_header.dart';

/// "Рекомендации" header + product grid, for filling sparse screens
/// (empty favorites, cart). Cards include the favorite (heart) button.
class RecommendedProductsSliver extends ConsumerWidget {
  const RecommendedProductsSliver({
    super.key,
    this.excludeIds = const {},
    this.horizontalPadding = 16,
    this.topPadding = 28,
    this.maxItems = 10,
  });

  /// Products already shown on the screen (cart lines, favorites).
  final Set<String> excludeIds;
  final double horizontalPadding;
  final double topPadding;
  final int maxItems;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recommendations = ref.watch(
      homeProductSectionProvider(HomeProductSectionFilter.recommendations),
    );
    final products = (recommendations.asData?.value ?? const [])
        .where((product) => !excludeIds.contains(product.id))
        .take(maxItems)
        .toList();

    if (products.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            topPadding,
            horizontalPadding,
            12,
          ),
          sliver: SliverToBoxAdapter(
            child: HomeSectionHeader(
              titleKey: 'home.recommendations',
              onTap: () => context.push(
                RouteNames.productFeedPath(
                  HomeProductSectionFilter.recommendations.name,
                ),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          sliver: SliverGrid(
            gridDelegate: ProductGridLayout.delegate(context),
            delegate: SliverChildBuilderDelegate(
              (context, index) =>
                  HomeProductCard(product: products[index], expanded: true),
              childCount: products.length,
            ),
          ),
        ),
      ],
    );
  }
}
