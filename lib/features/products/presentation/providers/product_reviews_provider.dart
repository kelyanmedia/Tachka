import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/app_product_review.dart';
import '../../data/models/create_product_review_request.dart';
import '../../data/models/products_page_result.dart';
import 'category_products_provider.dart';

class ProductReviewsState {
  const ProductReviewsState({
    required this.reviews,
    required this.meta,
    this.isLoadingMore = false,
  });

  final List<AppProductReview> reviews;
  final ProductsPageMeta meta;
  final bool isLoadingMore;

  bool get hasMore => meta.hasMore;

  ProductReviewsState copyWith({
    List<AppProductReview>? reviews,
    ProductsPageMeta? meta,
    bool? isLoadingMore,
  }) {
    return ProductReviewsState(
      reviews: reviews ?? this.reviews,
      meta: meta ?? this.meta,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

final productReviewsProvider = AsyncNotifierProvider.family<
    ProductReviewsNotifier, ProductReviewsState, String>(
  ProductReviewsNotifier.new,
);

class ProductReviewsNotifier extends AsyncNotifier<ProductReviewsState> {
  ProductReviewsNotifier(this.slug);

  final String slug;

  @override
  Future<ProductReviewsState> build() async {
    final result =
        await ref.read(productsRepositoryProvider).fetchProductReviews(slug);
    return ProductReviewsState(
      reviews: result.reviews,
      meta: result.meta,
    );
  }

  Future<bool> loadMore() async {
    final current = state.asData?.value;
    if (current == null || !current.hasMore || current.isLoadingMore) {
      return false;
    }

    state = AsyncData(current.copyWith(isLoadingMore: true));

    try {
      final nextPage = current.meta.currentPage + 1;
      final result = await ref.read(productsRepositoryProvider).fetchProductReviews(
            slug,
            page: nextPage,
          );

      final existingIds = current.reviews.map((r) => r.id).toSet();
      final appended = result.reviews
          .where((review) => !existingIds.contains(review.id))
          .toList(growable: false);

      state = AsyncData(
        ProductReviewsState(
          reviews: [...current.reviews, ...appended],
          meta: result.meta,
        ),
      );
      return true;
    } catch (_) {
      state = AsyncData(current.copyWith(isLoadingMore: false));
      return false;
    }
  }
}

Future<String> submitProductReview(
  WidgetRef ref, {
  required String slug,
  required int rating,
  required String body,
}) async {
  final message = await ref.read(productsRepositoryProvider).submitProductReview(
        slug,
        CreateProductReviewRequest(
          rating: rating,
          body: body,
        ),
      );
  // Review is pending moderation — list may not include it yet.
  ref.invalidate(productReviewsProvider(slug));
  return message;
}
