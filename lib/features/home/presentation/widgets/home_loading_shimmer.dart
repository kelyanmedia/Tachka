import 'package:flutter/material.dart';

import '../../../../core/widgets/app_shimmer.dart';
import '../theme/home_layout.dart';
import 'home_blog_section.dart';
import 'home_categories_section.dart';
import 'home_edge_to_edge_list.dart';
import 'home_product_card.dart';
import 'home_product_section.dart';
import 'home_promo_banner.dart';
import 'home_promo_carousel.dart';

/// Clipped side of a banner card, matching the carousel peek.
class _BannerPeekBone extends StatelessWidget {
  const _BannerPeekBone({
    required this.width,
    required this.cardWidth,
    required this.height,
    required this.showRightEdge,
  });

  final double width;
  final double cardWidth;
  final double height;
  final bool showRightEdge;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ClipRect(
        child: OverflowBox(
          alignment:
              showRightEdge ? Alignment.centerRight : Alignment.centerLeft,
          minWidth: cardWidth,
          maxWidth: cardWidth,
          minHeight: height,
          maxHeight: height,
          child: ShimmerBox(
            width: cardWidth,
            height: height,
            borderRadius: HomePromoCarousel.borderRadius,
          ),
        ),
      ),
    );
  }
}

/// Home loading skeletons — mirrors banners / categories / products / promo / blog.
abstract final class HomeLoadingShimmer {
  static Widget banner(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final metrics = HomePromoCarousel.metricsFor(
          context,
          constraints.maxWidth,
        );
        final card = ShimmerBox(
          width: metrics.cardWidth,
          height: metrics.cardHeight,
          borderRadius: HomePromoCarousel.borderRadius,
        );

        return SizedBox(
          height: metrics.cardHeight,
          child: AppShimmer(
            child: metrics.peek <= 0
                ? Center(child: card)
                : Row(
                    children: [
                      _BannerPeekBone(
                        width: metrics.peek,
                        cardWidth: metrics.cardWidth,
                        height: metrics.cardHeight,
                        showRightEdge: true,
                      ),
                      const SizedBox(width: HomePromoCarousel.cardGap),
                      card,
                      const SizedBox(width: HomePromoCarousel.cardGap),
                      _BannerPeekBone(
                        width: metrics.peek,
                        cardWidth: metrics.cardWidth,
                        height: metrics.cardHeight,
                        showRightEdge: false,
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  static Widget categories(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppShimmer(
          child: ShimmerBox(width: 140, height: 22, borderRadius: 8),
        ),
        const SizedBox(height: HomeLayout.headerToContentSpacing),
        HomeEdgeToEdgeList(
          height: HomeCategoryCard.height,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 4,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (_, _) => const AppShimmer(
            child: ShimmerBox(
              width: HomeCategoryCard.width,
              height: HomeCategoryCard.height,
              borderRadius: HomeCategoryCard.borderRadius,
            ),
          ),
        ),
      ],
    );
  }

  static Widget productSections(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppShimmer(
          child: ShimmerBox(width: 160, height: 22, borderRadius: 8),
        ),
        const SizedBox(height: HomeLayout.headerToContentSpacing),
        HomeEdgeToEdgeList(
          height: HomeProductSection.sectionHeight,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 3,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (_, _) => const AppShimmer(child: _ProductCardBone()),
        ),
      ],
    );
  }

  static Widget promoBanner(BuildContext context) {
    return const AppShimmer(
      child: ShimmerBox(
        width: double.infinity,
        height: HomePromoBanner.height,
        borderRadius: HomePromoBanner.borderRadius,
      ),
    );
  }

  static Widget blog(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppShimmer(
          child: ShimmerBox(width: 100, height: 22, borderRadius: 8),
        ),
        const SizedBox(height: HomeLayout.headerToContentSpacing),
        HomeEdgeToEdgeList(
          height: HomeBlogCard.totalHeight,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 2,
          separatorBuilder: (_, _) =>
              const SizedBox(width: HomeBlogSection.cardSpacing),
          itemBuilder: (_, _) => const AppShimmer(
            child: ShimmerBox(
              width: HomeBlogCard.width,
              height: HomeBlogCard.totalHeight,
              borderRadius: HomeBlogCard.borderRadius,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProductCardBone extends StatelessWidget {
  const _ProductCardBone();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: HomeProductCard.width,
      height: HomeProductCard.totalHeight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShimmerBox(
            width: HomeProductCard.imageWidth,
            height: HomeProductCard.imageHeight,
            borderRadius: HomeProductCard.imageBorderRadius,
          ),
          const SizedBox(height: HomeProductCard.contentGap),
          const ShimmerBox(width: 90, height: 16, borderRadius: 6),
          const SizedBox(height: HomeProductCard.contentGap),
          Row(
            children: [
              const Expanded(
                child: ShimmerBox(height: 18, borderRadius: 6),
              ),
              const SizedBox(width: 8),
              ShimmerBox(
                width: HomeProductCard.addButtonSize,
                height: HomeProductCard.addButtonSize,
                borderRadius: HomeProductCard.addButtonRadius,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
