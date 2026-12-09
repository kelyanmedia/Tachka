import 'package:carpro_uz/features/products/data/models/catalog_filters_result.dart';
import 'package:carpro_uz/features/products/data/products_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('max-only price filter still sends price_min=0 so the API does not 422',
      () {
    final params = const ProductsQuery(
      applyPriceFilter: true,
      maxPrice: 20000,
      brands: ['carpro-10c5e108'],
    ).toQueryParameters();

    expect(params['price_min'], 0);
    expect(params['price_max'], 20000);
    expect(params.containsKey('min_price'), isFalse);
    expect(params.containsKey('max_price'), isFalse);
    expect(params['brand'], 'carpro-10c5e108');
  });

  test('min-only price filter still sends a price_max ceiling', () {
    final params = const ProductsQuery(
      applyPriceFilter: true,
      minPrice: 10000,
    ).toQueryParameters();

    expect(params['price_min'], 10000);
    expect(params['price_max'], ProductsQuery.fallbackMaxPrice.round());
  });

  test('min and max price send price_min and price_max', () {
    final params = const ProductsQuery(
      applyPriceFilter: true,
      minPrice: 10000,
      maxPrice: 1000000,
    ).toQueryParameters();

    expect(params['price_min'], 10000);
    expect(params['price_max'], 1000000);
    expect(params.containsKey('min_price'), isFalse);
    expect(params.containsKey('max_price'), isFalse);
  });

  test('catalog filters pair price_min with price_max', () {
    final params = const CatalogFiltersQuery(
      brand: 'carpro-10c5e108',
      priceMax: 1000000,
    ).toQueryParameters();

    expect(params['price_min'], 0);
    expect(params['price_max'], 1000000);
    expect(params.containsKey('min_price'), isFalse);
    expect(params.containsKey('max_price'), isFalse);
  });
}
