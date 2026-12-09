import 'package:carpro_uz/features/orders/data/models/orders_page_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('OrdersPageResult parses paginated API payload', () {
    final result = OrdersPageResult.fromJson({
      'data': [
        {
          'id': 42,
          'order_number': '2256',
          'status': {
            'value': 'delivered',
            'label': 'Доставлен',
          },
          'payment_status': {
            'value': 'paid',
            'label': 'Оплачен',
          },
          'delivery_method_code': 'pickup',
          'delivery_address': 'Amir Temur 51',
          'comment': '',
          'customer': {
            'name': 'Ivan',
            'phone': '+998901234567',
            'email': 'user@example.com',
          },
          'totals': {
            'grand_total': {
              'amount': '920000',
              'currency': 'UZS',
              'formatted': '920 000 UZS',
            },
          },
          'created_at': '2026-04-22T10:00:00Z',
          'items': [],
          'tracking': [],
        },
      ],
      'meta': {
        'current_page': 1,
        'last_page': 1,
        'per_page': 20,
        'total': 1,
      },
    });

    expect(result.orders, hasLength(1));
    expect(result.orders.first.orderNumber, '2256');
    expect(result.meta.total, 1);
  });
}
