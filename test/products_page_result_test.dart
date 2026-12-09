import 'package:carpro_uz/features/products/data/models/products_page_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ProductsPageResult parses paginated API payload', () {
    final result = ProductsPageResult.fromJson({
      'data': [
        {
          'id': 12,
          'slug': 'ceramic-coat',
          'name': 'Ceramic Coat',
          'subtitle': '500 ml',
          'short_description': 'Protection',
          'price': {
            'amount': '250000',
            'currency': 'UZS',
            'formatted': '250 000 UZS',
          },
          'old_price': {
            'amount': '300000',
            'currency': 'UZS',
            'formatted': '300 000 UZS',
          },
          'image': '/storage/products/coat.png',
          'availability': {
            'value': 'in_stock',
            'label': 'В наличии',
          },
          'rating': 4.5,
          'reviews_count': 3,
          'is_bestseller': true,
          'is_new': false,
          'is_recommended': false,
          'is_on_promo': false,
          'category': {
            'id': 2,
            'slug': 'protect',
            'name': 'Protect',
          },
          'brand': {
            'id': 1,
            'slug': 'carpro',
            'name': 'CarPro',
          },
          'description': 'Full description',
          'variants': const [],
          'images': const [],
          'specifications': const [],
        },
      ],
      'meta': {
        'current_page': 1,
        'last_page': 1,
        'per_page': 20,
        'total': 1,
      },
    });

    expect(result.products, hasLength(1));
    expect(result.products.first.slug, 'ceramic-coat');
    expect(result.products.first.price.amountValue, 250000);
    expect(result.products.first.category.slug, 'protect');
    expect(result.meta.total, 1);
  });

  test('product count comes only from meta.total', () {
    final result = ProductsPageResult.fromJson({
      'data': const [
        {'id': 1, 'slug': 'a', 'name': 'A'},
        {'id': 2, 'slug': 'b', 'name': 'B'},
      ],
      'count': 2,
      'total_count': 2,
      'meta': {
        'current_page': 1,
        'last_page': 3,
        'per_page': 2,
        'count': 2,
        'total_count': 2,
        'total': 40,
      },
    });

    expect(result.meta.total, 40);
  });

  test('product count ignores count and total_count when total is absent', () {
    final result = ProductsPageResult.fromJson({
      'data': const [
        {'id': 1, 'slug': 'a', 'name': 'A'},
      ],
      'count': 9,
      'total_count': 9,
      'meta': {
        'current_page': 1,
        'last_page': 1,
        'per_page': 20,
        'count': 9,
        'total_count': 9,
      },
    });

    expect(result.meta.total, 0);
  });
}
