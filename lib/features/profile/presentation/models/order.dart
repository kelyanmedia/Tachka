import 'order_line_item.dart';

enum OrderStatus {
  inProgress,
  delivered,
  cancelled,
}

enum OrderFilter {
  all,
  delivered,
  cancelled,
}

enum OrderDeliveryMethod {
  pickup,
  bts,
  yandex,
  detailShop,
  transasia,
  emu,
  other,
}

class Order {
  const Order({
    required this.id,
    required this.apiId,
    required this.number,
    required this.date,
    required this.deliveryMethod,
    required this.amount,
    required this.status,
    required this.statusValue,
    required this.items,
    this.statusLabel,
    this.deliveryLabel,
  });

  /// Route / display key (usually `order_number`).
  final String id;

  /// Numeric API order id used by `/v1/orders/{order}/cancel`.
  final int apiId;

  /// API `order_number` (e.g. `CP-000003`).
  final String number;
  final DateTime date;
  final OrderDeliveryMethod deliveryMethod;
  final int amount;
  final OrderStatus status;
  final String statusValue;
  final List<OrderLineItem> items;
  final String? statusLabel;

  /// Backend label, for example `Detail Shop` or `Yandex.Delivery`.
  final String? deliveryLabel;

  /// Finished orders open the detail page (repeat / review).
  bool get isFinished =>
      status == OrderStatus.delivered || status == OrderStatus.cancelled;

  /// Short numeric label for list cards (e.g. `2256`).
  String get displayNumber => apiId > 0 ? '$apiId' : number;
}
