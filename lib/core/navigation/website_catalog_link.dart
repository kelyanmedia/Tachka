import '../../app/router/route_names.dart';

/// Maps website catalog/banner URLs to in-app routes.
///
/// Live banners use `https://carpro.uz/catalog?brand=shine-systems-45b3f1da`.
abstract final class WebsiteCatalogLink {
  static String? brandId(String rawUrl) {
    return _query(rawUrl, const ['brand', 'brand_id', 'brand_slug']);
  }

  static String? categoryId(String rawUrl) {
    return _query(rawUrl, const ['category', 'category_id', 'category_slug']);
  }

  static String? inAppRoute(String rawUrl) {
    final brand = brandId(rawUrl);
    if (brand != null) return RouteNames.brandPath(brand);

    final category = categoryId(rawUrl);
    if (category != null) return RouteNames.categoryDetailPath(category);

    final uri = _uri(rawUrl);
    if (uri == null) return null;

    final path = uri.path;
    if (path.startsWith('/product/')) {
      final parts = path.split('/').where((part) => part.isNotEmpty);
      if (parts.isNotEmpty) {
        return RouteNames.productDetailPath(parts.last);
      }
    }
    if (path.startsWith('/brand/') || path.startsWith('/category/')) {
      return path;
    }
    if (path == '/catalog' || path == '/' || path.isEmpty) return null;
    if (rawUrl.trim().startsWith('/')) return path;

    return null;
  }

  static Uri? _uri(String rawUrl) {
    final url = rawUrl.trim();
    if (url.isEmpty) return null;
    if (url.startsWith('/')) {
      return Uri.tryParse('https://carpro.uz$url');
    }
    return Uri.tryParse(url);
  }

  static String? _query(String rawUrl, List<String> keys) {
    final uri = _uri(rawUrl);
    if (uri == null) return null;
    for (final key in keys) {
      final value = uri.queryParameters[key]?.trim() ?? '';
      if (value.isNotEmpty) return value;
    }
    return null;
  }
}
