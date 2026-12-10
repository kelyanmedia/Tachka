import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/app_product.dart';
import 'category_products_provider.dart';
import 'related_products_provider.dart';

final productDetailProvider = FutureProvider.family<AppProduct, String>(
  (ref, slug) async {
    return ref.read(productsRepositoryProvider).fetchProductBySlug(slug);
  },
);

/// Stock changes with every order — ours or another customer's. A product
/// opened a second time must not show the count cached on the first visit,
/// so re-fetch it in the background (the old data stays on screen meanwhile).
void refreshCachedProductDetail(WidgetRef ref, String slug) {
  if (slug.trim().isEmpty || !ref.exists(productDetailProvider(slug))) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!ref.context.mounted) return;
    ref.invalidate(productDetailProvider(slug));
  });
}

/// After an order the server has already taken the items off stock.
/// Drop every cached product so the app shows the new counts at once.
void invalidateProductStock(WidgetRef ref) {
  ref.invalidate(productDetailProvider);
  ref.invalidate(relatedProductsProvider);
  ref.invalidate(categoryProductsProvider);
}
