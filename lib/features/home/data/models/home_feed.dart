import '../../../products/data/models/app_product.dart';

class HomeFeed {
  const HomeFeed({
    required this.bestsellers,
    required this.newArrivals,
    required this.recommendations,
  });

  final List<AppProduct> bestsellers;
  final List<AppProduct> newArrivals;
  final List<AppProduct> recommendations;

  bool get hasProducts =>
      bestsellers.isNotEmpty ||
      newArrivals.isNotEmpty ||
      recommendations.isNotEmpty;

  factory HomeFeed.fromResponse(Map<String, dynamic> json) {
    final data = json['data'];
    final payload = data is Map<String, dynamic> ? data : json;

    return HomeFeed(
      bestsellers: _parseProducts(payload['bestsellers']),
      newArrivals: _parseProducts(payload['new_arrivals']),
      recommendations: _parseProducts(payload['recommendations']),
    );
  }

  static List<AppProduct> _parseProducts(dynamic value) {
    if (value is Map<String, dynamic>) {
      value = value['data'] ?? value['products'] ?? value['items'];
    }
    if (value is! List) {
      return const [];
    }

    final products = <AppProduct>[];
    for (final item in value) {
      if (item is! Map<String, dynamic>) continue;
      try {
        products.add(AppProduct.fromJson(item));
      } catch (_) {
        // Skip a malformed card instead of hiding the whole home section.
      }
    }
    return products;
  }
}
