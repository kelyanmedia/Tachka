import 'package:flutter_test/flutter_test.dart';

import 'package:carpro_uz/features/profile/data/models/user_promo_code.dart';
import 'package:carpro_uz/features/profile/presentation/models/promo_code.dart';

void main() {
  test('parses /v1/promo-codes response schema', () {
    final items = UserPromoCode.listFromResponse({
      'data': [
        {
          'id': '12',
          'code': 'WELCOME20',
          'title': 'Скидка на первый заказ',
          'description': 'При заказе от 200 000 сум',
          'discount': {
            'type': {'value': 'percent', 'label': 'Процент'},
            'value': '20',
            'formatted': '20%',
          },
          'min_order_amount': {
            'amount': '200000',
            'currency': 'UZS',
            'formatted': '200 000',
          },
          'starts_at': '2026-01-01T00:00:00Z',
          'expires_at': '2026-12-01T00:00:00Z',
          'is_used': false,
          'is_active': 'true',
          'used_order_number': null,
          'added_at': '2026-01-02T00:00:00Z',
          'used_at': null,
        },
        {
          'id': '13',
          'code': 'OLD10',
          'title': 'Старый промокод',
          'description': 'Уже использован',
          'discount': {
            'type': {'value': 'fixed', 'label': 'Фиксированная'},
            'value': '10000',
            'formatted': '10 000 сум',
          },
          'min_order_amount': {
            'amount': '100000',
            'currency': 'UZS',
            'formatted': '100 000',
          },
          'starts_at': '2025-01-01T00:00:00Z',
          'expires_at': '2025-06-01T00:00:00Z',
          'is_used': true,
          'is_active': 'false',
          'used_order_number': 'CP-1001',
          'added_at': '2025-01-02T00:00:00Z',
          'used_at': '2025-02-01T00:00:00Z',
        },
      ],
      'meta': {'current_page': 1, 'total': 2},
    });

    expect(items, hasLength(2));

    final active = items.first.toPresentation();
    expect(active.code, 'WELCOME20');
    expect(active.discountFormatted, '20%');
    expect(active.minOrderAmount, 200000);
    expect(active.minOrderFormatted, '200 000');
    expect(active.status, PromoCodeStatus.active);
    expect(active.expiresAt, isNotNull);

    final used = items[1].toPresentation();
    expect(used.status, PromoCodeStatus.used);
    expect(used.usedOrderNumber, 'CP-1001');
    expect(used.discountFormatted, '10 000 сум');
  });
}
