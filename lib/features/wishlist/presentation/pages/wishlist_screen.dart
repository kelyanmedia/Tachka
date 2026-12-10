import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../home/presentation/widgets/recommended_products_sliver.dart';
import '../../../../core/widgets/page_loading_shimmer.dart';
import '../../../../core/widgets/product_grid_layout.dart';
import '../../../categories/presentation/widgets/categories_app_bar.dart';
import '../../../home/presentation/widgets/home_product_card.dart';
import '../../../main/presentation/widgets/main_bottom_nav.dart';
import '../providers/wishlist_provider.dart';

class WishlistScreen extends ConsumerStatefulWidget {
  const WishlistScreen({super.key});

  static const horizontalPadding = 16.0;

  @override
  ConsumerState<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends ConsumerState<WishlistScreen> {
  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final productsAsync = ref.watch(wishlistProductsProvider);
    final favoritesCount = ref.watch(wishlistCountProvider);

    return Scaffold(
      backgroundColor: context.scaffoldFill,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CategoriesAppBar(
            title: 'home.nav_favorites'.tr(),
            showBackButton: false,
            trailing: favoritesCount > 0
                ? Text(
                    'cart.item_count'.tr(
                      namedArgs: {'count': '$favoritesCount'},
                    ),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: palette.subtitle,
                    ),
                  )
                : null,
          ),
          Expanded(
            child: productsAsync.when(
              skipLoadingOnReload: true,
              skipLoadingOnRefresh: true,
              loading: () => const PageLoadingShimmer.productGrid(),
              error: (_, __) => Center(
                child: IconButton(
                  onPressed: () =>
                      ref.read(wishlistControllerProvider).refresh(),
                  icon: Icon(Icons.refresh_rounded, color: palette.title),
                ),
              ),
              data: (products) {
                if (products.isEmpty) {
                  return CustomScrollView(
                    physics: const ClampingScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.only(top: 40),
                        sliver: SliverToBoxAdapter(
                          child: EmptyStateView(
                            iconAsset: ResIcons.favorites,
                            title: 'wishlist.empty_title'.tr(),
                            subtitle: 'wishlist.empty_subtitle'.tr(),
                            actionLabel: 'home.nav_catalog'.tr(),
                            onAction: () => context.go(RouteNames.catalog),
                          ),
                        ),
                      ),
                      const RecommendedProductsSliver(topPadding: 40),
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: MainBottomNav.overlayExtent(context),
                        ),
                      ),
                    ],
                  );
                }

                // Same as the cart: the saved products, then «Рекомендации»
                // (without the ones already in favorites).
                return CustomScrollView(
                  cacheExtent: 280,
                  physics: const ClampingScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: WishlistScreen.horizontalPadding,
                      ),
                      sliver: SliverGrid(
                        gridDelegate: ProductGridLayout.delegate(context),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => HomeProductCard(
                            product: products[index],
                            expanded: true,
                          ),
                          childCount: products.length,
                          addAutomaticKeepAlives: false,
                        ),
                      ),
                    ),
                    RecommendedProductsSliver(
                      excludeIds: {
                        for (final product in products) product.id,
                      },
                      topPadding: 32,
                    ),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: MainBottomNav.overlayExtent(context) + 16,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
