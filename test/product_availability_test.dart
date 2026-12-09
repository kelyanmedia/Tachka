import 'package:carpro_uz/features/home/presentation/models/home_models.dart';
import 'package:carpro_uz/features/products/data/models/app_product.dart';
import 'package:carpro_uz/features/products/presentation/mappers/product_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('out of stock variants hide the add button even if availability is in_stock', () {
    final product = AppProduct.fromJson({
      'id': 1,
      'slug': 'wax',
      'name': 'Wax',
      'availability': {'value': 'in_stock', 'label': 'В наличии'},
      'variants': [
        {'id': 10, 'volume': '500 ml', 'stock': 0, 'is_default': true},
      ],
    });

    final item = mapAppProductToHomeItem(product);

    expect(item.hasStockInfo, isTrue);
    expect(item.availableCount, 0);
    expect(item.isAvailableForSale, isFalse);
  });

  test('availability out_of_stock hides the add button', () {
    final product = AppProduct.fromJson({
      'id': 2,
      'slug': 'polish',
      'name': 'Polish',
      'availability': 'out_of_stock',
    });

    expect(mapAppProductToHomeItem(product).isAvailableForSale, isFalse);
  });

  test('in_stock without stock info can still be purchased', () {
    final product = AppProduct.fromJson({
      'id': 3,
      'slug': 'cleaner',
      'name': 'Cleaner',
      'availability': {'value': 'in_stock', 'label': 'В наличии'},
    });

    expect(mapAppProductToHomeItem(product).isAvailableForSale, isTrue);
  });

  test('availability.stock is used for remaining count', () {
    final product = AppProduct.fromJson({
      'id': 479,
      'slug': 'shine-systems-blackstar-cernitel-reziny-750-ml',
      'name': 'Shine Systems BlackStar',
      'availability': {
        'value': 'in_stock',
        'label': 'В наличии',
        'stock': 63,
      },
      'variants': const [],
    });

    final item = mapAppProductToHomeItem(product);

    expect(item.availableCount, 63);
    expect(item.hasStockInfo, isTrue);
    expect(item.isAvailableForSale, isTrue);
  });

  test('product-level stock 0 hides the add button', () {
    const item = HomeProductItem(
      id: '4',
      title: 'Pad',
      subtitle: '',
      price: 1000,
      oldPrice: 0,
      imagePaths: [],
      availableCount: 0,
      hasStockInfo: true,
      availabilityValue: 'in_stock',
    );

    expect(item.isAvailableForSale, isFalse);
  });
}
