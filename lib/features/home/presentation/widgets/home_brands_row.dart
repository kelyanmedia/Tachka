import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../brands/presentation/brand_catalog.dart';
import '../../../../core/images/network_image_cache.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../../brands/data/models/app_brand.dart';
import '../../../brands/presentation/providers/brands_provider.dart';
import 'home_edge_to_edge_list.dart';

class HomeBrandsRow extends ConsumerWidget {
  const HomeBrandsRow({super.key});

  static const tileSize = 64.0;
  static const radius = 16.0;
  static const gap = 12.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brands = brandsWithoutRazliv(
      ref.watch(brandsProvider).asData?.value ?? const <AppBrand>[],
    );
    if (brands.isEmpty) return const SizedBox.shrink();

    return HomeEdgeToEdgeList(
      height: 88,
      itemCount: brands.length,
      separatorBuilder: (_, _) => const SizedBox(width: gap),
      itemBuilder: (context, index) {
        final brand = brands[index];
        return _BrandTile(
          label: brand.name.toUpperCase(),
          onTap: () => openBrandProducts(context, brand),
          child: ColoredBox(
            color: context.palette.fieldFill,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: brand.logoUrl.isEmpty
                  ? const SizedBox.shrink()
                  : CachedNetworkImage(
                      imageUrl: brand.logoUrl,
                      fit: BoxFit.contain,
                      memCacheWidth:
                          NetworkImageCache.pixels(context, tileSize),
                      maxWidthDiskCache:
                          NetworkImageCache.pixels(context, tileSize),
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _BrandTile extends StatelessWidget {
  const _BrandTile({
    required this.label,
    required this.onTap,
    required this.child,
  });

  final String label;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TapArea(
      onTap: onTap,
      borderRadius: BorderRadius.circular(HomeBrandsRow.radius),
      child: SizedBox(
        width: HomeBrandsRow.tileSize,
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(HomeBrandsRow.radius),
              child: SizedBox(
                width: HomeBrandsRow.tileSize,
                height: HomeBrandsRow.tileSize,
                child: child,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 1.1,
                color: context.palette.title,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
