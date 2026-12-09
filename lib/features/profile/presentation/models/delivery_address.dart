import '../../../../core/maps/geo_point.dart';

class DeliveryAddress {
  const DeliveryAddress({
    required this.id,
    this.title = '',
    this.text = '',
    this.city = '',
    this.apartment = '',
    this.entrance = '',
    this.floor = '',
    this.comment = '',
    this.point,
    this.isPrimary = false,
  });

  final String id;
  final String title;
  final String text;
  final String city;
  final String apartment;
  final String entrance;
  final String floor;
  final String comment;
  final GeoPoint? point;
  final bool isPrimary;

  bool get hasContent =>
      text.trim().isNotEmpty || point != null || city.trim().isNotEmpty;

  String get displayName {
    final name = title.trim();
    if (name.isNotEmpty) return name;
    return '';
  }

  /// Full line for checkout / order payload.
  String get checkoutAddressLine {
    final parts = <String>[
      if (city.trim().isNotEmpty) city.trim(),
      if (text.trim().isNotEmpty) text.trim(),
      if (apartment.trim().isNotEmpty) 'кв. ${apartment.trim()}',
      if (entrance.trim().isNotEmpty) 'подъезд ${entrance.trim()}',
      if (floor.trim().isNotEmpty) 'этаж ${floor.trim()}',
    ];
    return parts.join(', ');
  }

  DeliveryAddress copyWith({
    String? title,
    String? text,
    String? city,
    String? apartment,
    String? entrance,
    String? floor,
    String? comment,
    GeoPoint? point,
    bool? isPrimary,
    bool clearPoint = false,
  }) {
    return DeliveryAddress(
      id: id,
      title: title ?? this.title,
      text: text ?? this.text,
      city: city ?? this.city,
      apartment: apartment ?? this.apartment,
      entrance: entrance ?? this.entrance,
      floor: floor ?? this.floor,
      comment: comment ?? this.comment,
      point: clearPoint ? null : (point ?? this.point),
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'text': text,
      'city': city,
      'apartment': apartment,
      'entrance': entrance,
      'floor': floor,
      'comment': comment,
      'latitude': point?.latitude,
      'longitude': point?.longitude,
      'is_primary': isPrimary,
    };
  }

  factory DeliveryAddress.fromJson(Map<String, dynamic> json) {
    final lat = json['latitude'];
    final lng = json['longitude'];
    GeoPoint? point;
    if (lat is num && lng is num) {
      point = GeoPoint(latitude: lat.toDouble(), longitude: lng.toDouble());
    }

    return DeliveryAddress(
      id: json['id']?.toString() ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: json['title']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      apartment: json['apartment']?.toString() ?? '',
      entrance: json['entrance']?.toString() ?? '',
      floor: json['floor']?.toString() ?? '',
      comment: json['comment']?.toString() ?? '',
      point: point,
      isPrimary: json['is_primary'] == true,
    );
  }
}
