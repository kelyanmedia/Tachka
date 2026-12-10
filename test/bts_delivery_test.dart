import 'package:carpro_uz/features/orders/data/models/bts_models.dart';
import 'package:carpro_uz/features/orders/data/models/create_order_request.dart';
import 'package:carpro_uz/features/orders/data/models/delivery_method.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses BTS directory (regions and branches)', () {
    final regions = BtsDirectoryItem.listFromResponse({
      'data': [
        {'code': '01', 'name': 'город Ташкент'},
        {'code': '', 'name': 'broken'},
      ],
    });
    expect(regions.single.code, '01');

    final branches = BtsDirectoryItem.listFromResponse({
      'data': [
        {
          'code': '0101',
          'name': 'YAKKASAROY',
          'address': "Yakkasaroy tumani, Bobur ko'chasi 22",
        },
      ],
    });
    expect(branches.single.address, contains('Bobur'));
  });

  test('parses suggestions and resolve for BTS courier', () {
    final suggestions = AddressSuggestion.listFromResponse({
      'data': [
        {
          'place_id': 'carpro_place_1',
          'address': 'улица Шахрисабз 25, Ташкент, Узбекистан',
          'main_text': 'улица Шахрисабз 25',
          'secondary_text': 'Ташкент, Узбекистан',
        },
      ],
    });
    expect(suggestions.single.placeId, 'carpro_place_1');

    final resolved = ResolvedAddress.fromResponse({
      'data': {
        'address': "Shahrisabz ko'chasi 25, Toshkent",
        'latitude': 41.3061461,
        'longitude': 69.281612,
        'delivery_address_token': 'carpro_place_1',
        'bts_location': {'region_code': '01', 'city_code': '0101'},
      },
    });
    expect(resolved.deliveryAddressToken, 'carpro_place_1');
    expect(resolved.btsRegionCode, '01');
    expect(resolved.btsCityCode, '0101');
    expect(resolved.isTokenFresh, isTrue);

    final noLocation = ResolvedAddress.fromResponse({
      'data': {'delivery_address_token': 't', 'bts_location': null},
    });
    expect(noLocation.btsRegionCode, isNull);

    final stale = ResolvedAddress.fromResponse(
      {'data': {'delivery_address_token': 't'}},
      now: DateTime.now().subtract(const Duration(minutes: 10)),
    );
    expect(stale.isTokenFresh, isFalse);
  });

  test('order body carries BTS fields', () {
    const branch = CreateOrderRequest(
      customerName: 'A',
      customerPhone: '+998901234567',
      customerEmail: '',
      deliveryMethodCode: 'bts',
      deliveryAddress: 'YAKKASAROY',
      btsDeliveryType: 'branch',
      btsRegionCode: '01',
      btsCityCode: '0101',
      btsBranchCode: '0135',
    );
    final json = branch.toJson();
    expect(json['bts_delivery_type'], 'branch');
    expect(json['bts_region_code'], '01');
    expect(json['bts_city_code'], '0101');
    expect(json['bts_branch_code'], '0135');
    expect(json.containsKey('delivery_address_token'), isFalse);

    const courier = CreateOrderRequest(
      customerName: 'A',
      customerPhone: '+998901234567',
      customerEmail: '',
      deliveryMethodCode: 'bts',
      deliveryAddress: 'Shahrisabz 25',
      btsDeliveryType: 'courier',
      btsRegionCode: '01',
      btsCityCode: '0101',
      deliveryAddressToken: 'carpro_place_1',
    );
    expect(courier.toJson()['delivery_address_token'], 'carpro_place_1');
    expect(courier.toJson().containsKey('bts_branch_code'), isFalse);
  });

  test('delivery method exposes BTS options', () {
    final bts = DeliveryMethod.fromJson({
      'code': 'bts',
      'label': 'BTS почта',
      'fee': {'amount': '30000.00', 'currency': 'UZS'},
      'is_pickup': false,
      'requires_branch': true,
      'bts_delivery_types': ['courier', 'branch'],
    });
    expect(bts.isBts, isTrue);
    expect(bts.btsDeliveryTypes, ['courier', 'branch']);
    expect(bts.fee, 30000);
  });
}
