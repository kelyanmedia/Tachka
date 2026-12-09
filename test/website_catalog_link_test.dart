import 'package:carpro_uz/core/navigation/website_catalog_link.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('banner catalog?brand= opens the brand screen', () {
    expect(
      WebsiteCatalogLink.inAppRoute(
        'https://carpro.uz/catalog?brand=shine-systems-45b3f1da',
      ),
      '/brand/shine-systems-45b3f1da',
    );
    expect(
      WebsiteCatalogLink.brandId(
        'https://carpro.uz/catalog?brand=carpro-10c5e108',
      ),
      'carpro-10c5e108',
    );
  });

  test('banner catalog?category= opens the category screen', () {
    expect(
      WebsiteCatalogLink.inAppRoute('https://carpro.uz/catalog?category=wash'),
      '/category/wash',
    );
  });
}
