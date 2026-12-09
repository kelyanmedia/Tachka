import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/app_product.dart';
import 'category_products_provider.dart';

final productDetailProvider = FutureProvider.family<AppProduct, String>(
  (ref, slug) async {
    return ref.read(productsRepositoryProvider).fetchProductBySlug(slug);
  },
);
