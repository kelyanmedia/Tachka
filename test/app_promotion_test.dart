import 'package:carpro_uz/features/promotions/data/models/app_promotion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppPromotion parses /v1/promotions response', () {
    final promotions = AppPromotion.listFromResponse({
      'data': [
        {
          'slug': 'summer-sale',
          'title': 'Summer Sale',
          'description': 'Up to 30% off',
          'image': '/storage/promotions/summer.png',
          'cta_url': '/catalog',
        },
      ],
    });

    expect(promotions, hasLength(1));
    expect(promotions.first.slug, 'summer-sale');
    expect(promotions.first.title, 'Summer Sale');
    expect(promotions.first.description, 'Up to 30% off');
    expect(promotions.first.ctaUrl, '/catalog');
    expect(promotions.first.imageUrl, endsWith('/storage/promotions/summer.png'));
  });

  test('AppPromotion.listFromResponse returns empty list for missing data', () {
    expect(AppPromotion.listFromResponse({}), isEmpty);
    expect(AppPromotion.listFromResponse({'data': null}), isEmpty);
  });
}
