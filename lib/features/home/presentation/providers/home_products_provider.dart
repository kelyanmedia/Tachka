import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/images/network_image_cache.dart';
import '../../../../core/localization/app_locale_code_provider.dart';
import '../../../../core/network/dio_provider.dart';
import '../../../products/data/models/app_product.dart';
import '../../../products/presentation/mappers/product_mapper.dart';
import '../../data/home_api.dart';
import '../../data/home_repository.dart';
import '../../data/models/home_feed.dart';
import '../models/home_models.dart';

enum HomeProductSectionFilter {
  bestsellers,
  recommendations,
  newArrivals,
  onPromo,
}

final homeApiProvider = Provider<HomeApi>((ref) {
  return HomeApi(ref.watch(dioProvider));
});

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository(ref.watch(homeApiProvider));
});

final homeFeedProvider = FutureProvider<HomeFeed>((ref) async {
  // Refetch when language changes so Accept-Language-backed copy updates.
  ref.watch(appLocaleCodeProvider);

  // Use /v1/home sections as the site does. Do not slice one catalog page
  // into bestsellers / recommendations — that showed the wrong products.
  final feed = await ref.read(homeRepositoryProvider).fetchHome();
  _warmHomeImages(feed);
  return feed;
});

void _warmHomeImages(HomeFeed feed) {
  final urls = <String>[];
  for (final product in [
    ...feed.bestsellers,
    ...feed.recommendations,
    ...feed.newArrivals,
  ]) {
    final url = product.imageUrl.trim();
    if (url.isEmpty) continue;
    urls.add(url);
    if (urls.length >= 8) break;
  }
  for (final url in urls) {
    unawaited(AppImageCacheManager.instance.downloadFile(url));
  }
}

final homeProductSectionProvider =
    Provider.family<AsyncValue<List<HomeProductItem>>, HomeProductSectionFilter>(
  (ref, filter) {
    final languageCode = ref.watch(appLocaleCodeProvider);
    return ref.watch(homeFeedProvider).when(
          loading: () => const AsyncLoading(),
          error: (error, stackTrace) => AsyncError(error, stackTrace),
          data: (feed) {
            final items = _sectionProducts(feed, filter)
                .map(
                  (product) => mapAppProductToHomeItem(
                    product,
                    languageCode: languageCode,
                  ),
                )
                .toList();
            return AsyncData(items);
          },
        );
  },
);

List<AppProduct> _sectionProducts(
  HomeFeed feed,
  HomeProductSectionFilter filter,
) {
  return switch (filter) {
    HomeProductSectionFilter.bestsellers => feed.bestsellers,
    HomeProductSectionFilter.recommendations => feed.recommendations,
    HomeProductSectionFilter.newArrivals => feed.newArrivals,
    HomeProductSectionFilter.onPromo => _promoProducts(feed),
  };
}

List<AppProduct> _promoProducts(HomeFeed feed) {
  final seen = <String>{};
  final promo = <AppProduct>[];

  for (final product in [
    ...feed.bestsellers,
    ...feed.recommendations,
    ...feed.newArrivals,
  ]) {
    if (!product.isOnPromo) continue;

    final key = product.routeId;
    if (!seen.add(key)) continue;

    promo.add(product);
  }

  return promo;
}
