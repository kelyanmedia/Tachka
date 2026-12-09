import 'app_product_review.dart';
import 'products_page_result.dart';

class ProductReviewsPageResult {
  const ProductReviewsPageResult({
    required this.reviews,
    required this.meta,
  });

  final List<AppProductReview> reviews;
  final ProductsPageMeta meta;

  factory ProductReviewsPageResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final reviews = data is List
        ? data
            .whereType<Map<String, dynamic>>()
            .map(AppProductReview.fromJson)
            .toList()
        : const <AppProductReview>[];

    return ProductReviewsPageResult(
      reviews: reviews,
      // Laravel paginator puts current_page/last_page on the root,
      // not always in `meta` (unlike GET /v1/products).
      meta: ProductsPageMeta.fromResponse(json, itemCount: reviews.length),
    );
  }
}
