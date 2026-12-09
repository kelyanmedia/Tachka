import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../core/images/network_image_cache.dart';
import '../../../../core/widgets/figma_effect100_surface.dart';
import '../../../brands/data/models/app_brand.dart';
import '../../../brands/presentation/brand_catalog.dart';
import 'category_grid_card.dart';

class BrandGridCard extends StatelessWidget {
  const BrandGridCard({super.key, required this.brand});

  final AppBrand brand;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fill = isDark ? FigmaEffect100.darkFill : FigmaEffect100.lightFill;
    final logoUrl = brand.logoUrl;

    return GestureDetector(
      onTap: () => openBrandProducts(context, brand),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = CategoryGridCard.isCompact(constraints.maxWidth);
          final inset = compact
              ? CategoryGridCard.compactPadding
              : CategoryGridCard.padding;
          final gap = compact
              ? CategoryGridCard.compactGap
              : CategoryGridCard.contentGap;
          final radius = BorderRadius.circular(
            compact
                ? CategoryGridCard.compactRadius
                : CategoryGridCard.borderRadius,
          );
          return FigmaEffect100Surface(
            applyBackgroundBlur: false,
            borderRadius: radius,
            fill: fill,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              constraints: BoxConstraints(
                minWidth: constraints.maxWidth >= CategoryGridCard.minWidth
                    ? CategoryGridCard.minWidth
                    : 0,
              ),
              padding: EdgeInsets.fromLTRB(inset, inset, inset, inset - 2),
              child: Column(
                children: [
                  Text(
                    brand.name,
                    maxLines: compact ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    textHeightBehavior: _textHeightBehavior,
                    style: CategoryGridCard.titleStyle(
                      color: palette.title,
                      compact: compact,
                    ),
                  ),
                  SizedBox(height: gap),
                  Expanded(
                    child: logoUrl.isEmpty
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            child: CachedNetworkImage(
                              imageUrl: logoUrl,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.contain,
                              alignment: Alignment.center,
                              memCacheWidth: NetworkImageCache.pixels(
                                context,
                                160,
                              ),
                              maxWidthDiskCache: NetworkImageCache.pixels(
                                context,
                                160,
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
