import 'package:carpro_uz/core/navigation/website_catalog_link.dart';
import 'package:carpro_uz/features/banners/data/models/app_banner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('live banner CTA opens that brand catalog', () {
    final banners = AppBanner.listFromResponse({
      'data': [
        {
          'title': 'SHINE SYSTEMS',
          'subtitle': 'Шампуни',
          'image': 'https://carpro.uz/storage/banners/shine-desktop.webp',
          'mobile_image': 'https://carpro.uz/storage/banners/shine-mobile.webp',
          'primary_cta_url':
              'https://carpro.uz/catalog?brand=shine-systems-45b3f1da',
          'secondary_cta_url': null,
        },
        {
          'title': 'CARPRO',
          'primary_cta_url':
              'https://carpro.uz/catalog?brand=carpro-10c5e108',
        },
      ],
    });

    expect(banners, hasLength(2));
    expect(
      WebsiteCatalogLink.inAppRoute(banners.first.ctaUrl),
      '/brand/shine-systems-45b3f1da',
    );
    expect(
      WebsiteCatalogLink.inAppRoute(banners.last.ctaUrl),
      '/brand/carpro-10c5e108',
    );
  });
}
