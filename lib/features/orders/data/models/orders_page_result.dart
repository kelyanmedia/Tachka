import '../../../products/data/models/products_page_result.dart';
import 'create_order_result.dart';

class OrdersPageResult {
  const OrdersPageResult({
    required this.orders,
    required this.meta,
  });

  final List<CreatedOrder> orders;
  final ProductsPageMeta meta;

  factory OrdersPageResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'];

    return OrdersPageResult(
      orders: data is List
          ? data
              .whereType<Map<String, dynamic>>()
              .map(CreatedOrder.fromJson)
              .toList()
          : const [],
      meta: ProductsPageMeta.fromJson(json['meta'] as Map<String, dynamic>?),
    );
  }
}
