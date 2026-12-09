import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../products/data/products_api.dart';
import '../../../products/presentation/providers/category_products_provider.dart';
import '../../../profile/presentation/models/order_line_item.dart';

/// Review API requires `/v1/products/{slug}/reviews`.
/// Order items often omit `product_slug`, so resolve it from catalog.
Future<String> resolveReviewProductSlug(
  WidgetRef ref,
  OrderLineItem? item,
) async {
  if (item == null) return '';

  final existing = item.productSlug?.trim() ?? '';
  if (existing.isNotEmpty) return existing;

  final repo = ref.read(productsRepositoryProvider);
  final title = item.title.trim();
  final productId = item.productId;

  // 1) Direct fetch by product id (many APIs accept id in the same path).
  if (productId != null && productId > 0) {
    try {
      final product = await repo.fetchProductBySlug('$productId');
      final slug = product.slug.trim();
      if (slug.isNotEmpty) return slug;
    } catch (_) {}
  }

  // 2) Search by title and match id / name (single request).
  if (title.isNotEmpty) {
    try {
      final page = await repo.fetchProducts(
        ProductsQuery(search: title, perPage: 30),
      );
      final products = page.products;

      if (productId != null && productId > 0) {
        for (final product in products) {
          if (product.id == productId && product.slug.trim().isNotEmpty) {
            return product.slug.trim();
          }
        }
      }

      final lower = title.toLowerCase();
      for (final product in products) {
        final productName = product.name.resolve().trim().toLowerCase();
        if (productName == lower && product.slug.trim().isNotEmpty) {
          return product.slug.trim();
        }
      }
      for (final product in products) {
        final productName = product.name.resolve().trim().toLowerCase();
        if (productName.contains(lower) && product.slug.trim().isNotEmpty) {
          return product.slug.trim();
        }
      }
    } catch (_) {}
  }

  return '';
}
