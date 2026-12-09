import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../../categories/presentation/models/category_filter_state.dart';
import '../../../search/data/search_api.dart';
import '../../data/models/products_page_result.dart';
import '../../data/products_api.dart';
import '../../data/products_repository.dart';
import '../utils/volume_product_filter.dart';

final productsApiProvider = Provider<ProductsApi>((ref) {
  return ProductsApi(ref.watch(dioProvider));
});

final searchApiProvider = Provider<SearchApi>((ref) {
  return SearchApi(ref.watch(dioProvider));
});

final productsRepositoryProvider = Provider<ProductsRepository>((ref) {
  return ProductsRepository(
    ref.watch(productsApiProvider),
    ref.watch(searchApiProvider),
  );
});

@immutable
class CategoryProductsQuery {
  const CategoryProductsQuery({
    required this.categorySlug,
    this.categoryId,
    this.relatedCategorySlugs = const [],
    this.relatedCategoryIds = const [],
    this.search = '',
    this.filter = CategoryFilterState.initial,
    this.applyPriceFilter = false,
  });

  final String categorySlug;
  final int? categoryId;
  final List<String> relatedCategorySlugs;
  final List<int> relatedCategoryIds;
  final String search;
  final CategoryFilterState filter;
  final bool applyPriceFilter;

  ProductsQuery toProductsQuery({int page = 1}) {
    return ProductsQuery(
      categorySlug: categorySlug,
      categoryId: categoryId,
      relatedCategorySlugs: relatedCategorySlugs,
      relatedCategoryIds: relatedCategoryIds,
      search: search,
      page: page,
      perPage: ProductsQueryPageSize.value,
      minPrice: filter.minPrice,
      maxPrice: filter.maxPrice,
      applyPriceFilter: applyPriceFilter ||
          filter.minPrice != null ||
          filter.maxPrice != null,
      brands: filter.brands,
      categories: filter.categories,
      attributes: filter.attributes,
      availability: filter.availability,
      sort: filter.sort,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CategoryProductsQuery &&
        other.categorySlug == categorySlug &&
        other.categoryId == categoryId &&
        listEquals(other.relatedCategorySlugs, relatedCategorySlugs) &&
        listEquals(other.relatedCategoryIds, relatedCategoryIds) &&
        other.search == search &&
        other.applyPriceFilter == applyPriceFilter &&
        other.filter.minPrice == filter.minPrice &&
        other.filter.maxPrice == filter.maxPrice &&
        listEquals(other.filter.brands, filter.brands) &&
        listEquals(other.filter.categories, filter.categories) &&
        listEquals(other.filter.attributes, filter.attributes) &&
        listEquals(other.filter.availability, filter.availability) &&
        other.filter.volumeValue == filter.volumeValue &&
        other.filter.sort == filter.sort;
  }

  @override
  int get hashCode => Object.hash(
        categorySlug,
        categoryId,
        Object.hashAll(relatedCategorySlugs),
        Object.hashAll(relatedCategoryIds),
        search,
        applyPriceFilter,
        filter.minPrice,
        filter.maxPrice,
        Object.hashAll(filter.brands),
        Object.hashAll(filter.categories),
        Object.hashAll(filter.attributes),
        Object.hashAll(filter.availability),
        filter.volumeValue,
        filter.sort,
      );
}

final categoryProductsProvider =
    FutureProvider.family<ProductsPageResult, CategoryProductsQuery>(
  (ref, query) async {
    final result = await ref.read(productsRepositoryProvider).fetchProducts(
          query.toProductsQuery(),
        );

    return applyLocalCatalogFilters(
      result,
      volume: query.filter.volumeValue,
      minPrice: query.filter.minPrice,
      maxPrice: query.filter.maxPrice,
    );
  },
);
