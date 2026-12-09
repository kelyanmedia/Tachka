import 'package:dio/dio.dart';

import 'models/app_product.dart';
import 'models/catalog_filters_result.dart';
import 'models/create_product_inquiry_request.dart';
import 'models/create_product_review_request.dart';
import 'models/product_reviews_page_result.dart';
import 'models/product_video.dart';
import 'models/products_page_result.dart';

abstract final class ProductsEndpoints {
  static const products = '/v1/products';
  static const catalogFilters = '/v1/catalog/filters';
}

class ProductsQuery {
  const ProductsQuery({
    this.categorySlug,
    this.categoryId,
    this.relatedCategorySlugs = const [],
    this.relatedCategoryIds = const [],
    this.search,
    this.page = 1,
    this.perPage = ProductsQueryPageSize.value,
    this.minPrice,
    this.maxPrice,
    this.applyPriceFilter = false,
    this.brands = const [],
    this.categories = const [],
    this.attributes = const [],
    this.availability = const [],
    this.sort,
  });

  final String? categorySlug;
  final int? categoryId;
  final List<String> relatedCategorySlugs;
  final List<int> relatedCategoryIds;
  final String? search;
  final int page;
  final double? minPrice;
  final double? maxPrice;
  final bool applyPriceFilter;
  final List<String> brands;
  final List<String> categories;
  final List<String> attributes;
  final List<String> availability;
  final String? sort;
  final int? perPage;

  /// Used when the user sets only "до … UZS" so `price_max` is never sent
  /// without `price_min`.
  static const fallbackMaxPrice = 10000000.0;

  bool get hasCategoryFilter =>
      (categorySlug != null && categorySlug!.isNotEmpty) ||
      (categoryId != null && categoryId! > 0) ||
      categories.isNotEmpty;

  bool get hasSearchQuery {
    final trimmedSearch = search?.trim();
    return trimmedSearch != null && trimmedSearch.isNotEmpty;
  }

  ProductsQuery withoutCategoryFilter() {
    return ProductsQuery(
      search: search,
      page: page,
      minPrice: minPrice,
      maxPrice: maxPrice,
      applyPriceFilter: applyPriceFilter,
      brands: brands,
      attributes: attributes,
      availability: availability,
      sort: sort,
      perPage: perPage,
    );
  }

  Map<String, dynamic> toQueryParameters() {
    final params = _sharedQueryParameters();

    final trimmedSearch = search?.trim();
    if (trimmedSearch != null && trimmedSearch.isNotEmpty) {
      params['search'] = trimmedSearch;
      params['q'] = trimmedSearch;
    }

    return params;
  }

  Map<String, dynamic> toSearchQueryParameters() {
    final params = _sharedQueryParameters();

    final trimmedSearch = search?.trim();
    if (trimmedSearch != null && trimmedSearch.isNotEmpty) {
      params['q'] = trimmedSearch;
    }

    return params;
  }

  Map<String, dynamic> _sharedQueryParameters() {
    final params = <String, dynamic>{
      'page': page,
    };

    if (categorySlug != null && categorySlug!.isNotEmpty) {
      params['category_slug'] = categorySlug;
      params['category'] = categorySlug;
    }

    if (categoryId != null && categoryId! > 0) {
      params['category_id'] = categoryId;
    }

    if (categories.isNotEmpty) {
      // ListFormat.multiCompatible encodes as categories[]=...
      params['categories'] = categories;
    }

    if (brands.length == 1) {
      params['brand'] = brands.first;
    } else if (brands.length > 1) {
      params['brands'] = brands;
    }

    if (attributes.isNotEmpty) {
      final cleaned = attributes
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty)
          .toList(growable: false);
      if (cleaned.isNotEmpty) {
        // Do NOT use key 'attributes[]' here — multiCompatible already adds [].
        // Using both produces attributes[][]=x → attributes.0 fails validation.string.
        params['attributes'] = cleaned;
      }
    }

    if (availability.isNotEmpty) {
      final cleaned = availability
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty)
          .toList(growable: false);
      if (cleaned.isNotEmpty) {
        params['availability'] = cleaned;
      }
    }

    if (applyPriceFilter && (minPrice != null || maxPrice != null)) {
      // Backend filters only when BOTH bounds are present as `price_min` /
      // `price_max`. `price_max` alone returns 422; `min_price`/`max_price`
      // are ignored (so "до 20 000" looked like an endless load).
      params['price_min'] = (minPrice ?? 0).round();
      params['price_max'] =
          (maxPrice ?? ProductsQuery.fallbackMaxPrice).round();
    }

    final trimmedSort = sort?.trim();
    if (trimmedSort != null && trimmedSort.isNotEmpty) {
      params['sort'] = trimmedSort;
    }

    if (perPage != null && perPage! > 0) {
      params['per_page'] = perPage;
    }

    return params;
  }
}

class ProductsApi {
  const ProductsApi(this._dio);

  final Dio _dio;

  Future<ProductsPageResult> fetchProducts(ProductsQuery query) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ProductsEndpoints.products,
      queryParameters: query.toQueryParameters(),
      options: Options(listFormat: ListFormat.multiCompatible),
    );

    return ProductsPageResult.fromJson(response.data ?? {});
  }

  Future<CatalogFiltersResult> fetchCatalogFilters(
    CatalogFiltersQuery query,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ProductsEndpoints.catalogFilters,
      queryParameters: query.toQueryParameters(),
      options: Options(listFormat: ListFormat.multiCompatible),
    );

    return CatalogFiltersResult.fromJson(response.data ?? {});
  }

  Future<AppProduct> fetchProductBySlug(String slug) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${ProductsEndpoints.products}/$slug',
    );

    final data = response.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw FormatException('Invalid product response for slug: $slug');
    }

    return AppProduct.fromJson(data);
  }

  Future<List<ProductVideo>> fetchProductVideos(String slug) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${ProductsEndpoints.products}/$slug/videos',
    );

    final root = response.data ?? {};
    final data = root['data'] ?? root['videos'] ?? root;
    return ProductVideo.listFromJson(data);
  }

  Future<ProductReviewsPageResult> fetchProductReviews(
    String slug, {
    int page = 1,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${ProductsEndpoints.products}/$slug/reviews',
      queryParameters: {'page': page},
    );

    return ProductReviewsPageResult.fromJson(response.data ?? {});
  }

  Future<String> submitProductReview(
    String slug,
    CreateProductReviewRequest request,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '${ProductsEndpoints.products}/$slug/reviews',
      data: request.toJson(),
    );

    final data = response.data ?? const <String, dynamic>{};
    final message = data['message']?.toString().trim() ?? '';
    if (message.isNotEmpty) {
      return message;
    }

    return 'Отзыв отправлен на модерацию';
  }

  Future<String> submitProductInquiry(
    String slug,
    CreateProductInquiryRequest request,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '${ProductsEndpoints.products}/$slug/inquiry',
      data: request.toJson(),
    );

    final data = response.data ?? const <String, dynamic>{};
    final message = data['message']?.toString().trim() ?? '';
    if (message.isNotEmpty) {
      return message;
    }

    return 'Заявка по товару принята';
  }
}
