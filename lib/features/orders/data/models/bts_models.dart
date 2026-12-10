/// BTS region / city-district / branch from `GET /delivery/bts/directory`.
class BtsDirectoryItem {
  const BtsDirectoryItem({
    required this.code,
    required this.name,
    this.address = '',
  });

  final String code;
  final String name;

  /// Only branches carry an address.
  final String address;

  factory BtsDirectoryItem.fromJson(Map<String, dynamic> json) {
    return BtsDirectoryItem(
      code: (json['code'] ?? '').toString().trim(),
      name: (json['name'] ?? '').toString().trim(),
      address: (json['address'] ?? '').toString().trim(),
    );
  }

  static List<BtsDirectoryItem> listFromResponse(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((item) => BtsDirectoryItem.fromJson(Map<String, dynamic>.from(item)))
        .where((item) => item.code.isNotEmpty && item.name.isNotEmpty)
        .toList(growable: false);
  }

  @override
  bool operator ==(Object other) =>
      other is BtsDirectoryItem && other.code == code;

  @override
  int get hashCode => code.hashCode;
}

/// One row of `GET /addresses/suggestions`.
class AddressSuggestion {
  const AddressSuggestion({
    required this.placeId,
    required this.address,
    this.mainText = '',
    this.secondaryText = '',
  });

  final String placeId;
  final String address;
  final String mainText;
  final String secondaryText;

  factory AddressSuggestion.fromJson(Map<String, dynamic> json) {
    return AddressSuggestion(
      placeId: (json['place_id'] ?? '').toString().trim(),
      address: (json['address'] ?? '').toString().trim(),
      mainText: (json['main_text'] ?? '').toString().trim(),
      secondaryText: (json['secondary_text'] ?? '').toString().trim(),
    );
  }

  static List<AddressSuggestion> listFromResponse(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((item) => AddressSuggestion.fromJson(Map<String, dynamic>.from(item)))
        .where((item) => item.placeId.isNotEmpty)
        .toList(growable: false);
  }
}

/// `GET /addresses/resolve?place_id=…&for_bts=1`.
///
/// [deliveryAddressToken] goes to `POST /orders` and is valid for 10 minutes
/// after the suggestion. [btsRegionCode] / [btsCityCode] are filled when the
/// server could match the address to a BTS region and district.
class ResolvedAddress {
  const ResolvedAddress({
    required this.address,
    required this.deliveryAddressToken,
    required this.resolvedAt,
    this.latitude,
    this.longitude,
    this.btsRegionCode,
    this.btsCityCode,
  });

  final String address;
  final String deliveryAddressToken;
  final DateTime resolvedAt;
  final double? latitude;
  final double? longitude;
  final String? btsRegionCode;
  final String? btsCityCode;

  /// The server keeps the token for 10 minutes; leave a margin for the
  /// order request itself.
  bool get isTokenFresh =>
      DateTime.now().difference(resolvedAt) < const Duration(minutes: 9);

  factory ResolvedAddress.fromResponse(
    Map<String, dynamic> json, {
    DateTime? now,
  }) {
    final raw = json['data'];
    final data = raw is Map ? Map<String, dynamic>.from(raw) : json;
    final location = _parseBtsLocation(data['bts_location']);
    return ResolvedAddress(
      address: (data['address'] ?? '').toString().trim(),
      deliveryAddressToken:
          (data['delivery_address_token'] ?? '').toString().trim(),
      resolvedAt: now ?? DateTime.now(),
      latitude: _toDouble(data['latitude']),
      longitude: _toDouble(data['longitude']),
      btsRegionCode: location?.$1,
      btsCityCode: location?.$2,
    );
  }

  /// The pair of codes may come as `{region_code, city_code}` or as a list.
  static (String, String)? _parseBtsLocation(Object? value) {
    String? clean(Object? v) {
      final text = v?.toString().trim() ?? '';
      return text.isEmpty || text == 'null' ? null : text;
    }

    if (value is Map) {
      final region = clean(value['region_code'] ?? value['region']);
      final city = clean(
        value['city_code'] ?? value['city'] ?? value['district_code'],
      );
      if (region != null && city != null) return (region, city);
    }
    if (value is List && value.length >= 2) {
      final region = clean(value[0]);
      final city = clean(value[1]);
      if (region != null && city != null) return (region, city);
    }
    return null;
  }

  static double? _toDouble(Object? value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }
}

enum BtsDeliveryType {
  courier('courier'),
  branch('branch');

  const BtsDeliveryType(this.apiValue);

  final String apiValue;
}

/// What the customer chose in the BTS block of checkout.
class BtsSelection {
  const BtsSelection({
    this.type = BtsDeliveryType.courier,
    this.region,
    this.city,
    this.branch,
    this.address,
  });

  final BtsDeliveryType type;
  final BtsDirectoryItem? region;
  final BtsDirectoryItem? city;
  final BtsDirectoryItem? branch;

  /// Courier only.
  final ResolvedAddress? address;

  BtsSelection copyWith({
    BtsDeliveryType? type,
    BtsDirectoryItem? region,
    BtsDirectoryItem? city,
    BtsDirectoryItem? branch,
    ResolvedAddress? address,
    bool clearCity = false,
    bool clearBranch = false,
    bool clearAddress = false,
  }) {
    return BtsSelection(
      type: type ?? this.type,
      region: region ?? this.region,
      city: clearCity ? null : (city ?? this.city),
      branch: clearBranch ? null : (branch ?? this.branch),
      address: clearAddress ? null : (address ?? this.address),
    );
  }
}
