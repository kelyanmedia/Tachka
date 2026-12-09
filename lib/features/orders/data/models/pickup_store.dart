import '../../../../core/maps/geo_point.dart';

class PickupStore {
  const PickupStore({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.latitude,
    required this.longitude,
  });

  final int id;
  final String name;
  final String address;
  final String phone;
  final double latitude;
  final double longitude;

  GeoPoint get point => GeoPoint(latitude: latitude, longitude: longitude);

  String get displayAddress {
    final trimmedName = name.trim();
    final trimmedAddress = address.trim();

    if (trimmedName.isNotEmpty && trimmedAddress.isNotEmpty) {
      return '$trimmedName\n$trimmedAddress';
    }

    return trimmedName.isNotEmpty ? trimmedName : trimmedAddress;
  }

  factory PickupStore.fromJson(Map<String, dynamic> json) {
    return PickupStore(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      name: json['name']?.toString().trim() ?? '',
      address: json['address']?.toString().trim() ?? '',
      phone: json['phone']?.toString().trim() ?? '',
      latitude: _parseCoordinate(json['latitude']),
      longitude: _parseCoordinate(json['longitude']),
    );
  }

  static List<PickupStore> listFromResponse(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! List) {
      return const [];
    }

    return data
        .whereType<Map<String, dynamic>>()
        .map(PickupStore.fromJson)
        .where((store) => store.id > 0 || store.name.isNotEmpty)
        .toList();
  }

  static double _parseCoordinate(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString().trim() ?? '') ?? 0;
  }
}
