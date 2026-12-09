import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../search/data/search_api.dart';
import 'models/app_product.dart';
import 'models/catalog_filters_result.dart';
import 'models/create_product_inquiry_request.dart';
import 'models/create_product_review_request.dart';
import 'models/product_reviews_page_result.dart';
import 'models/product_video.dart';
import 'models/products_page_result.dart';
import 'products_api.dart';

class ProductsRepository {
  const ProductsRepository(this._productsApi, this._searchApi);

  final ProductsApi _productsApi;
  final SearchApi _searchApi;

  Future<ProductsPageResult> fetchProducts(ProductsQuery query) async {
    try {
      if (query.hasSearchQuery) {
        return _paged(await _searchApi.search(query), query);
      }

      return _paged(await _productsApi.fetchProducts(query), query);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<AppProduct> fetchProductBySlug(String slug) async {
    try {
      return await _productsApi.fetchProductBySlug(slug);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<List<ProductVideo>> fetchProductVideos(String slug) async {
    try {
      return await _productsApi.fetchProductVideos(slug);
    } on DioException catch (error) {
      final apiException = ApiException.fromDio(error);
      // Endpoint is not deployed on all environments yet.
      if (apiException.statusCode == 404) {
        return const [];
      }
      throw apiException;
    }
  }

  Future<ProductReviewsPageResult> fetchProductReviews(
    String slug, {
    int page = 1,
  }) async {
    try {
      return await _productsApi.fetchProductReviews(slug, page: page);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<CatalogFiltersResult> fetchCatalogFilters(
    CatalogFiltersQuery query,
  ) async {
    try {
      return await _productsApi.fetchCatalogFilters(query);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<String> submitProductReview(
    String slug,
    CreateProductReviewRequest request,
  ) async {
    try {
      return await _productsApi.submitProductReview(slug, request);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<String> submitProductInquiry(
    String slug,
    CreateProductInquiryRequest request,
  ) async {
    try {
      return await _productsApi.submitProductInquiry(slug, request);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  ProductsPageResult _paged(ProductsPageResult result, ProductsQuery query) {
    return result.ensurePaged(
      page: query.page,
      perPage: query.perPage ?? ProductsQueryPageSize.value,
    );
  }

}
