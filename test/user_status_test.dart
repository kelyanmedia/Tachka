import 'package:flutter_test/flutter_test.dart';

import 'package:carpro_uz/features/user_status/data/models/user_status.dart';

void main() {
  group('UserStatus.fromResponse', () {
    test('parses flat start payload', () {
      final status = UserStatus.fromResponse({
        'data': {
          'code': 'start',
          'label': 'Start',
        },
      });

      expect(status.kind, UserStatusKind.start);
      expect(status.label, 'Start');
      expect(status.isVisible, isTrue);
    });

    test('parses silver aliases from priority', () {
      final status = UserStatus.fromResponse({
        'data': {
          'status': {
            'value': 'silver',
            'name': 'Silver',
          },
        },
      });

      expect(status.kind, UserStatusKind.silver);
      expect(status.label, 'Silver');
      expect(status.kind.showsCarIcon, isTrue);
    });

    test('parses priority with icon url as silver', () {
      final status = UserStatus.fromResponse({
        'data': {
          'type': 'priority',
          'title': 'Silver',
          'icon_url': 'https://example.com/car.png',
        },
      });

      expect(status.kind, UserStatusKind.silver);
      expect(status.label, 'Silver');
      expect(status.iconUrl, 'https://example.com/car.png');
    });

    test('hides unknown statuses', () {
      final status = UserStatus.fromResponse({
        'data': {
          'code': 'vip',
          'label': 'VIP',
        },
      });

      expect(status.kind, UserStatusKind.unknown);
      expect(status.isVisible, isFalse);
    });

    test('parses root string data', () {
      final status = UserStatus.fromResponse({
        'data': 'gold',
      });

      expect(status.kind, UserStatusKind.gold);
      expect(status.isVisible, isTrue);
    });
  });
}
