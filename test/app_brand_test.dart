import 'package:flutter_test/flutter_test.dart';

import 'package:carpro_uz/features/brands/data/models/app_brand.dart';

void main() {
  test('parses /v1/brands response schema', () {
    final brands = AppBrand.listFromResponse({
      'data': [
        {
          'id': 1,
          'slug': 'carpro',
          'name': 'CarPro',
          'description': 'Professional car care',
          'logo': '/storage/brands/carpro.png',
          'color': '#C09360',
        },
        {
          'id': 2,
          'slug': 'gtechniq',
          'name': {'ru': 'Gtechniq', 'uz': 'Gtechniq'},
          'description': '',
          'logo': 'https://cdn.example.com/gtechniq.png',
          'color': '#111111',
        },
      ],
    });

    expect(brands, hasLength(2));
    expect(brands.first.slug, 'carpro');
    expect(brands.first.name, 'CarPro');
    expect(brands.first.logoUrl, contains('/storage/brands/carpro.png'));
    expect(brands[1].name, 'Gtechniq');
    expect(brands[1].logoUrl, 'https://cdn.example.com/gtechniq.png');
  });
}
