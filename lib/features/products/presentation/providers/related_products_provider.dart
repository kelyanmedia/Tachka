import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_locale_code_provider.dart';
import '../../data/products_api.dart';
import '../mappers/product_mapper.dart';
import '../../../home/presentation/models/home_models.dart';
import 'category_products_provider.dart';

@immutable
class RelatedProductsQuery {
  const RelatedProductsQuery({
    required this.categorySlug,
    required this.excludeProductId,
    this.categoryId,
  });

  final String categorySlug;
  final String excludeProductId;
  final int? categoryId;

  @override
  bool operator ==(Object other) {
    return other is RelatedProductsQuery &&
        other.categorySlug == categorySlug &&
        other.excludeProductId == excludeProductId &&
        other.categoryId == categoryId;
  }

  @override
  int get hashCode => Object.hash(categorySlug, excludeProductId, categoryId);
}

/// Same-category products from the API, excluding the opened product.
final relatedProductsProvider =
    FutureProvider.family<List<HomeProductItem>, RelatedProductsQuery>(
  (ref, query) async {
    final languageCode = ref.watch(appLocaleCodeProvider);

    if (query.categorySlug.isEmpty &&
        (query.categoryId == null || query.categoryId! <= 0)) {
      final page = await ref.read(productsRepositoryProvider).fetchProducts(
            const ProductsQuery(page: 1),
          );
      return page.products
          .where((product) => product.routeId != query.excludeProductId)
          .map(
            (product) => mapAppProductToHomeItem(
              product,
              languageCode: languageCode,
            ),
          )
          .toList(growable: false);
    }

    final page = await ref.read(productsRepositoryProvider).fetchProducts(
          ProductsQuery(
            categorySlug: query.categorySlug.isEmpty
                ? null
                : query.categorySlug,
            categoryId: query.categoryId,
            page: 1,
          ),
        );

    return page.products
        .where((product) => product.routeId != query.excludeProductId)
        .map(
          (product) => mapAppProductToHomeItem(
            product,
            languageCode: languageCode,
          ),
        )
        .toList(growable: false);
  },
);
