import 'package:carpro_uz/features/orders/data/models/delivery_method.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('DeliveryMethod parses API payload', () {
    final methods = DeliveryMethod.listFromResponse({
      'data': [
        {
          'code': 'bts',
          'label': 'BTS',
          'price': {
            'amount': '20000',
            'currency': 'UZS',
            'formatted': '20 000 UZS',
          },
        },
        {
          'code': 'pickup',
          'name': 'Самовывоз',
          'fee': 0,
          'is_pickup': true,
        },
      ],
    });

    expect(methods, hasLength(2));
    expect(methods.first.id, 'bts');
    expect(methods.first.label, 'BTS');
    expect(methods.first.fee, 20000);
    expect(methods.first.isPickup, isFalse);
    expect(methods.last.id, 'pickup');
    expect(methods.last.isPickup, isTrue);
    expect(methods.first.calculatedAtCheckout, isFalse);
  });

  test('Yandex delivery with a null fee is calculated at checkout', () {
    final methods = DeliveryMethod.listFromResponse({
      'data': [
        {
          'code': 'yandex',
          'label': 'Яндекс Доставка',
          'fee': null,
          'fee_is_estimate': true,
          'calculated_at_checkout': true,
        },
      ],
    });

    expect(methods.single.calculatedAtCheckout, isTrue);
    expect(methods.single.feeIsEstimate, isTrue);
    expect(methods.single.fee, 0);
  });
}
