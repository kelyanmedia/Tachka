import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/product_video.dart';
import 'product_detail_provider.dart';

/// Product videos from `GET /v1/products/{slug}` (`video_review` / `videos`).
///
/// Dedicated `GET .../videos` is not live yet (404), so we read embedded
/// fields on the product detail payload instead.
final productVideosProvider =
    FutureProvider.family<List<ProductVideo>, String>((ref, slug) async {
  final normalized = slug.trim();
  if (normalized.isEmpty) {
    return const [];
  }

  try {
    final product = await ref.watch(productDetailProvider(normalized).future);
    return product.videos;
  } catch (_) {
    return const [];
  }
});
