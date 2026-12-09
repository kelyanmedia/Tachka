import 'package:carpro_uz/features/checkout/data/models/address_suggestion.dart';
import 'package:carpro_uz/features/orders/data/models/create_order_request.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses address suggestions and resolved coordinates', () {
    final suggestions = AddressSuggestion.listFromResponse({
      'data': [
        {
          'place_id': 'places/abc 1',
          'address': 'Ташкент, Узбекистан',
          'main_text': 'Ташкент',
          'secondary_text': 'Узбекистан',
        },
      ],
    });
    final resolved = ResolvedAddress.fromResponse({
      'data': {
        'address': 'Ташкент, Узбекистан',
        'latitude': 41.3388621,
        'longitude': 69.285324,
        'place_id': 'ChIJ-canonical',
      },
    });

    expect(suggestions.single.placeId, 'places/abc 1');
    expect(suggestions.single.mainText, 'Ташкент');
    expect(resolved.latitude, 41.3388621);
    expect(resolved.longitude, 69.285324);
    expect(resolved.placeId, 'ChIJ-canonical');
  });

  test('order sends resolved address coordinates', () {
    final json = const CreateOrderRequest(
      customerName: 'Ivan',
      customerPhone: '901234567',
      customerEmail: 'a@b.c',
      deliveryMethodCode: 'yandex',
      deliveryAddress: 'Ташкент, Узбекистан',
      latitude: 41.3388621,
      longitude: 69.285324,
    ).toJson();

    expect(json['delivery_address'], 'Ташкент, Узбекистан');
    expect(json['delivery_latitude'], 41.3388621);
    expect(json['delivery_longitude'], 69.285324);
  });
}
