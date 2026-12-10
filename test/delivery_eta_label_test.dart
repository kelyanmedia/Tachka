import 'package:carpro_uz/core/maps/geo_point.dart';
import 'package:carpro_uz/features/orders/data/models/delivery_method.dart';
import 'package:carpro_uz/features/orders/presentation/utils/delivery_eta_label.dart';
import 'package:flutter_test/flutter_test.dart';

DeliveryMethod _method(String code, int? min, int? max) => DeliveryMethod(
      id: code,
      label: code,
      fee: 0,
      isPickup: false,
      minEtaDays: min,
      maxEtaDays: max,
    );

void main() {
  test('uses API day ranges, not calendar dates', () {
    expect(deliveryEtaLabel(_method('yandex', 1, 2), languageCode: 'ru'),
        '1–2 дня');
    expect(
        deliveryEtaLabel(_method('bts', 2, 5), languageCode: 'ru'), '2–5 дней');
    expect(deliveryEtaLabel(_method('detail_shop', 3, 7), languageCode: 'ru'),
        'В течение 3 дней');
    expect(deliveryEtaLabel(_method('detail_shop', 3, 7), languageCode: 'uz'),
        '3 kun ichida');
    expect(deliveryEtaLabel(_method('detail_shop', 3, 7), languageCode: 'en'),
        'Within 3 days');
    expect(deliveryEtaLabel(_method('courier', 3, 7), languageCode: 'ru'),
        'В течение недели');
    expect(deliveryEtaLabel(_method('pickup', 0, 1), languageCode: 'ru'),
        'до 1 дня');
    expect(deliveryEtaLabel(_method('bts', 2, 5), languageCode: 'uz'),
        '2–5 kun');
    expect(deliveryEtaLabel(_method('bts', 2, 5), languageCode: 'en'),
        '2–5 days');
  });

  test('russian plural forms', () {
    expect(formatEtaDays(1, 1, languageCode: 'ru'), '1 день');
    expect(formatEtaDays(3, 3, languageCode: 'ru'), '3 дня');
    expect(formatEtaDays(5, 11, languageCode: 'ru'), '5–11 дней');
    expect(formatEtaDays(14, 21, languageCode: 'ru'), '14–21 день');
    expect(formatEtaDays(0, 0, languageCode: 'ru'), 'Сегодня');
  });

  test('no eta from API → nothing shown', () {
    expect(deliveryEtaLabel(_method('x', null, null), languageCode: 'ru'),
        isNull);
  });

  test('parses live delivery-methods payload', () {
    final methods = DeliveryMethod.listFromResponse({
      'data': [
        {
          'code': 'yandex',
          'label': 'Yandex.Delivery',
          'fee': null,
          'fee_is_estimate': true,
          'calculated_at_checkout': true,
          'is_pickup': false,
          'requires_address': true,
          'min_eta_days': 1,
          'max_eta_days': 2,
        },
        {
          'code': 'bts',
          'label': 'BTS почта',
          'fee': {'amount': '30000.00', 'currency': 'UZS'},
          'is_pickup': false,
          'min_eta_days': 2,
          'max_eta_days': 5,
        },
      ],
    });
    expect(methods.first.calculatedAtCheckout, isTrue);
    expect(methods.last.fee, 30000);
    expect(deliveryEtaLabel(methods.last, languageCode: 'ru'), '2–5 дней');
  });

  test('Yandex courier time = drive + 20 min, rounded to 5', () {
    // Server-provided drive time wins.
    expect(yandexEtaMinutes(quotedDriveMinutes: 23), 45);
    expect(yandexEtaMinutes(routeMeters: 25000), 80);

    // Store in Sergeli → Shahrisabz 25 (≈7 km straight).
    const store = GeoPoint(latitude: 41.2525728, longitude: 69.2512344);
    const address = GeoPoint(latitude: 41.311081, longitude: 69.279737);
    final minutes = yandexEtaMinutes(from: store, to: address)!;
    expect(minutes, inInclusiveRange(35, 60));
    expect(minutes % 5, 0);

    expect(yandexEtaMinutes(), isNull);
    expect(formatEtaMinutes(45, languageCode: 'ru'), '≈ 45 мин');
    expect(formatEtaMinutes(80, languageCode: 'ru'), '≈ 1 ч 20 мин');
    expect(formatEtaMinutes(60, languageCode: 'uz'), '≈ 1 soat');
  });
}
