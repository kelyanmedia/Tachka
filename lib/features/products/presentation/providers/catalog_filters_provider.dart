import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../categories/presentation/models/category_filter_state.dart';
import '../../data/models/catalog_filters_result.dart';
import 'category_products_provider.dart';

@immutable
class CategoryFilterArgs {
  const CategoryFilterArgs({
    this.initialFilter = CategoryFilterState.initial,
    this.categorySlug,
    this.searchQuery,
  });

  final CategoryFilterState initialFilter;
  final String? categorySlug;
  final String? searchQuery;
}

CatalogFiltersQuery catalogFiltersQueryFrom({
  required CategoryFilterState filter,
  String? categorySlug,
  String? searchQuery,
}) {
  return CatalogFiltersQuery(
    q: searchQuery,
    category: categorySlug,
    categories: filter.categories,
    brands: filter.brands,
    brand: filter.brands.length == 1 ? filter.brands.first : null,
    attributes: filter.attributes,
    availability: filter.availability,
    priceMin: filter.minPrice?.round(),
    priceMax: filter.maxPrice?.round(),
    sort: filter.sort,
  );
}

final catalogFiltersProvider =
    FutureProvider.family<CatalogFiltersResult, CatalogFiltersQuery>(
  (ref, query) async {
    return ref.read(productsRepositoryProvider).fetchCatalogFilters(query);
  },
);
