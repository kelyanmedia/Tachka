import 'package:flutter_test/flutter_test.dart';

import 'package:carpro_uz/features/loyalty/data/models/loyalty_tier.dart';
import 'package:carpro_uz/features/user_status/data/models/user_status.dart';

void main() {
  test('parses /v1/loyalty/tiers response schema', () {
    final tiers = LoyaltyTier.listFromResponse({
      'data': [
        {
          'id': 1,
          'slug': 'silver',
          'name': 'Priority',
          'description': 'Скидка на заказы',
          'discount_percent': 10,
          'is_purchasable': true,
          'tariffs': [
            {
              'id': 11,
              'period': 'month',
              'label': '1 месяц',
              'price': {
                'amount': '99000',
                'currency': 'UZS',
                'formatted': '99 000',
              },
              'is_default': true,
            },
            {
              'id': 12,
              'period': 'year',
              'label': '1 год',
              'price': {
                'amount': '990000',
                'currency': 'UZS',
                'formatted': '990 000',
              },
              'is_default': false,
            },
          ],
        },
        {
          'id': 2,
          'slug': 'gold',
          'name': 'Exclusive',
          'description': '',
          'discount_percent': 20,
          'is_purchasable': true,
          'tariffs': [],
        },
      ],
    });

    expect(tiers, hasLength(2));
    expect(tiers.first.kind, UserStatusKind.silver);
    expect(tiers.first.discountPercent, 10);
    expect(tiers.first.defaultTariff?.label, '1 месяц');
    expect(tiers.first.defaultTariff?.price.amountValue, 99000);
    expect(tiers[1].kind, UserStatusKind.gold);
  });
}
