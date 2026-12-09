import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../categories/presentation/models/category_filter_state.dart';
import '../../../products/data/models/products_page_result.dart';
import '../../../products/data/products_api.dart';
import '../../../products/presentation/providers/category_products_provider.dart';
import '../../../products/presentation/utils/volume_product_filter.dart';

@immutable
class SearchProductsQuery {
  const SearchProductsQuery({
    this.search = '',
    this.filter = CategoryFilterState.initial,
    this.applyPriceFilter = false,
  });

  final String search;
  final CategoryFilterState filter;
  final bool applyPriceFilter;

  String get trimmedSearch => search.trim();

  bool get hasQuery => trimmedSearch.isNotEmpty;

  ProductsQuery toProductsQuery({int page = 1}) {
    return ProductsQuery(
      search: trimmedSearch,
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
    return other is SearchProductsQuery &&
        other.trimmedSearch == trimmedSearch &&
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
        trimmedSearch,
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

final searchProductsProvider =
    FutureProvider.family<ProductsPageResult, SearchProductsQuery>(
  (ref, query) async {
    if (!query.hasQuery) {
      return const ProductsPageResult(
        products: [],
        meta: ProductsPageMeta(
          currentPage: 1,
          lastPage: 1,
          perPage: 0,
          total: 0,
        ),
      );
    }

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
