import '../../../../core/maps/geo_point.dart';

import '../../presentation/models/delivery_address.dart';

class ProfileAddress {
  const ProfileAddress({
    required this.id,
    required this.title,
    required this.city,
    required this.street,
    required this.apartment,
    required this.entrance,
    required this.floor,
    required this.recipientName,
    required this.phone,
    required this.comment,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.fullLine,
    required this.isPrimary,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String city;
  final String street;
  final String apartment;
  final String entrance;
  final String floor;
  final String recipientName;
  final String phone;
  final String comment;
  final String country;
  final double? latitude;
  final double? longitude;
  final String fullLine;
  final bool isPrimary;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get displayLine {
    if (fullLine.isNotEmpty) return fullLine;

    final parts = <String>[
      if (city.isNotEmpty) city,
      if (street.isNotEmpty) street,
      if (apartment.isNotEmpty) 'кв. $apartment',
    ];
    return parts.join(', ');
  }

  DeliveryAddress toDeliveryAddress() {
    GeoPoint? point;
    if (latitude != null && longitude != null) {
      point = GeoPoint(latitude: latitude!, longitude: longitude!);
    }

    return DeliveryAddress(
      id: id,
      title: title,
      text: displayLine,
      city: city,
      apartment: apartment,
      entrance: entrance,
      floor: floor,
      comment: comment,
      point: point,
      isPrimary: isPrimary,
    );
  }

  factory ProfileAddress.fromJson(Map<String, dynamic> json) {
    return ProfileAddress(
      id: (json['id'] ?? '').toString().trim(),
      title: (json['title'] ?? '').toString().trim(),
      city: (json['city'] ?? '').toString().trim(),
      street: (json['street'] ?? '').toString().trim(),
      apartment: (json['apartment'] ?? '').toString().trim(),
      entrance: (json['entrance'] ?? '').toString().trim(),
      floor: (json['floor'] ?? '').toString().trim(),
      recipientName: (json['recipient_name'] ?? '').toString().trim(),
      phone: (json['phone'] ?? '').toString().trim(),
      comment: (json['comment'] ?? '').toString().trim(),
      country: (json['country'] ?? '').toString().trim(),
      latitude: _parseCoordinate(json['latitude']),
      longitude: _parseCoordinate(json['longitude']),
      fullLine: (json['full_line'] ?? '').toString().trim(),
      isPrimary: json['is_primary'] == true,
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
    );
  }

  factory ProfileAddress.fromResponse(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is Map<String, dynamic>) {
      return ProfileAddress.fromJson(data);
    }
    return ProfileAddress.fromJson(json);
  }

  static List<ProfileAddress> listFromResponse(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! List) return const [];

    final addresses = data
        .whereType<Map<String, dynamic>>()
        .map(ProfileAddress.fromJson)
        .where((address) => address.id.isNotEmpty)
        .toList(growable: true);

    addresses.sort((a, b) {
      if (a.isPrimary == b.isPrimary) return 0;
      return a.isPrimary ? -1 : 1;
    });

    return List<ProfileAddress>.unmodifiable(addresses);
  }

  /// Path param for `/v1/profile/addresses/{address}` (integer).
  int? get apiId => int.tryParse(id);

  static double? _parseCoordinate(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString().trim());
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    final raw = value.toString().trim();
    if (raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }
}
