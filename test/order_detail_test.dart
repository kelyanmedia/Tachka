import 'package:carpro_uz/features/orders/data/models/create_order_result.dart';
import 'package:carpro_uz/features/orders/presentation/mappers/order_mapper.dart';
import 'package:carpro_uz/features/profile/presentation/models/order.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CreatedOrder parses single order response', () {
    final order = CreatedOrder.fromJson({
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
      'items': [
        {
          'product_name': 'Ceramic Coating',
          'volume_label': '500 ml',
          'quantity': 1,
          'unit_price': {
            'amount': '920000',
            'currency': 'UZS',
            'formatted': '920 000 UZS',
          },
          'line_total': {
            'amount': '920000',
            'currency': 'UZS',
            'formatted': '920 000 UZS',
          },
          'image': 'https://carpro.uz/storage/products/1.png',
        },
      ],
      'tracking': [],
    });

    final mapped = mapCreatedOrderToProfileOrder(order);

    expect(mapped.number, '2256');
    expect(mapped.id, '2256');
    expect(mapped.apiId, 42);
    expect(mapped.status, OrderStatus.inProgress);
    expect(mapped.statusValue, 'new');
    expect(mapped.statusLabel, 'Новый');
    expect(mapped.amount, 920000);
    expect(mapped.items.first.imagePath, startsWith('https://'));
  });

  test('maps list order_number and pending status', () {
    final order = CreatedOrder.fromJson({
      'id': 3,
      'order_number': 'CP-000003',
      'status': {
        'value': 'pending',
        'label': 'Новый',
      },
      'payment_status': {
        'value': 'pending',
        'label': 'Ожидает оплаты',
      },
      'payment_method': 'cod',
      'delivery_method_code': 'bts',
      'delivery_address': 'Uzbekistan, Tashkent, Amir Temur Square',
      'comment': null,
      'customer': {
        'name': 'ibrokhimov',
        'phone': '937239333',
        'email': 'otabel@gmail.com',
      },
      'totals': {
        'items_total': {
          'amount': 700000.00,
          'currency': 'UZS',
          'formatted': '700 000 UZS',
        },
        'discount_total': {
          'amount': 0.00,
          'currency': 'UZS',
          'formatted': '0 UZS',
        },
        'delivery_fee': {
          'amount': 30000.00,
          'currency': 'UZS',
          'formatted': '30 000 UZS',
        },
        'grand_total': {
          'amount': 730000.00,
          'currency': 'UZS',
          'formatted': '730 000 UZS',
        },
      },
      'created_at': '2026-07-08T17:02:55+05:00',
    });

    final mapped = mapCreatedOrderToProfileOrder(order);

    expect(mapped.number, 'CP-000003');
    expect(mapped.id, 'CP-000003');
    expect(mapped.status, OrderStatus.inProgress);
    expect(mapped.statusValue, 'pending');
    expect(mapped.statusLabel, 'Новый');
    expect(mapped.amount, 730000);
    expect(mapped.deliveryMethod, OrderDeliveryMethod.bts);
  });

  test('keeps Yandex and Detail Shop instead of showing them as BTS', () {
    final yandex = mapCreatedOrderToProfileOrder(
      CreatedOrder.fromJson({
        'id': 7,
        'order_number': 'CP-000007',
        'delivery_method': {
          'code': 'yandex',
          'label': 'Yandex.Delivery',
        },
      }),
    );
    final detailShop = mapCreatedOrderToProfileOrder(
      CreatedOrder.fromJson({
        'id': 8,
        'order_number': 'CP-000008',
        'delivery_method_code': 'detail_shop',
        'delivery_method_label': 'Detail Shop',
      }),
    );

    expect(yandex.deliveryMethod, OrderDeliveryMethod.yandex);
    expect(yandex.deliveryLabel, 'Yandex.Delivery');
    expect(detailShop.deliveryMethod, OrderDeliveryMethod.detailShop);
    expect(detailShop.deliveryLabel, 'Detail Shop');
  });
}
