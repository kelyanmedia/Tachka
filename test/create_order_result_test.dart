import 'package:carpro_uz/features/orders/data/models/create_order_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CreateOrderResult parses API payload', () {
    final result = CreateOrderResult.fromJson({
      'data': {
        'id': 42,
        'order_number': '2256',
        'status': {
          'value': 'new',
          'label': 'Новый',
        },
        'payment_status': {
          'value': 'pending',
          'label': 'Ожидает оплаты',
        },
        'payment_method': 'Octobank',
        'delivery_method_code': 'bts',
        'delivery_address': 'Amir Temur 51',
        'comment': 'Call before delivery',
        'customer': {
          'name': 'Ivan',
          'phone': '+998901234567',
          'email': 'user@example.com',
        },
        'totals': {
          'items_total': {
            'amount': '1000000',
            'currency': 'UZS',
            'formatted': '1 000 000 UZS',
          },
          'discount_total': {
            'amount': '100000',
            'currency': 'UZS',
            'formatted': '100 000 UZS',
          },
          'delivery_fee': {
            'amount': '20000',
            'currency': 'UZS',
            'formatted': '20 000 UZS',
          },
          'grand_total': {
            'amount': '920000',
            'currency': 'UZS',
            'formatted': '920 000 UZS',
          },
        },
        'created_at': '2026-04-22T10:00:00Z',
        'items': [
          {
            'product_name': 'Ceramic Coating',
            'volume_label': '500 ml',
            'quantity': 1,
            'unit_price': {
              'amount': '1000000',
              'currency': 'UZS',
              'formatted': '1 000 000 UZS',
            },
            'line_total': {
              'amount': '1000000',
              'currency': 'UZS',
              'formatted': '1 000 000 UZS',
            },
            'image': '/storage/products/1.png',
          },
        ],
        'tracking': [
          {
            'status': 'new',
            'title': 'Заказ создан',
            'icon': 'check',
            'is_active': true,
            'reached_at': '2026-04-22T10:00:00Z',
          },
        ],
      },
      'message': 'Заказ оформлен',
    });

    expect(result.message, 'Заказ оформлен');
    expect(result.order.id, 42);
    expect(result.order.orderNumber, '2256');
    expect(result.order.status.label, 'Новый');
    expect(result.order.paymentStatus.label, 'Ожидает оплаты');
    expect(result.order.totals.grandTotal.amountValue, 920000);
    expect(result.order.items, hasLength(1));
    expect(result.order.tracking.first.isActive, isTrue);
    expect(result.order.createdAtDate, isNotNull);
  });

  test('CreatedOrder reads delivery_tracking and access token', () {
    final order = CreatedOrder.fromJson({
      'id': 7,
      'order_number': '9001',
      'access_token': 'guest-token',
      'delivery_method_code': 'bts',
      'delivery_tracking': [
        {
          'status': 'shipping',
          'title': 'В пути',
          'icon': 'truck',
          'is_active': true,
          'reached_at': '2026-10-07T14:10:00+05:00',
        },
      ],
    });

    expect(order.accessToken, 'guest-token');
    expect(order.deliveryMethodCode, 'bts');
    expect(order.tracking.single.title, 'В пути');
    expect(order.tracking.single.status, 'shipping');
    expect(order.tracking.single.isActive, isTrue);
    expect(order.tracking.single.reachedAt, '2026-10-07T14:10:00+05:00');
  });
}
