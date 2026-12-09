import 'package:flutter_test/flutter_test.dart';

import 'package:carpro_uz/features/loyalty/data/models/loyalty_status.dart';
import 'package:carpro_uz/features/user_status/data/models/user_status.dart';

void main() {
  test('parses /v1/loyalty/status response schema', () {
    final status = LoyaltyStatus.fromResponse({
      'data': {
        'tier': {
          'slug': 'priority',
          'name': 'Priority',
          'discount_percent': 10,
        },
        'discount_percent': 10,
        'subscription': {
          'expires_at': '2026-12-31T23:59:59Z',
          'period': 'year',
          'is_active': true,
        },
      },
    });

    expect(status.tier.slug, 'priority');
    expect(status.tier.name, 'Priority');
    expect(status.tier.kind, UserStatusKind.silver);
    expect(status.discountPercent, 10);
    expect(status.subscription.isActive, isTrue);
    expect(status.subscription.period, 'year');
    expect(status.subscription.expiresAt, isNotNull);

    final badge = status.toUserStatus();
    expect(badge.kind, UserStatusKind.silver);
    expect(badge.label, 'Priority');
    expect(badge.isVisible, isTrue);
  });

  test('falls back unknown tier to start for badge', () {
    final status = LoyaltyStatus.fromResponse({
      'data': {
        'tier': {
          'slug': '',
          'name': '',
          'discount_percent': 0,
        },
        'discount_percent': 0,
        'subscription': {
          'expires_at': '',
          'period': '',
          'is_active': false,
        },
      },
    });

    expect(status.toUserStatus().kind, UserStatusKind.start);
    expect(status.subscription.isActive, isFalse);
  });
}
