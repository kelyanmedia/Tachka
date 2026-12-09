import '../../../../core/json/json_parsers.dart';

class AddressSuggestion {
  const AddressSuggestion({
    required this.placeId,
    required this.address,
    required this.mainText,
    required this.secondaryText,
  });

  final String placeId;
  final String address;
  final String mainText;
  final String secondaryText;

  factory AddressSuggestion.fromJson(Map<String, dynamic> json) {
    return AddressSuggestion(
      placeId: json['place_id']?.toString() ?? '',
      address: json['address']?.toString().trim() ?? '',
      mainText: json['main_text']?.toString().trim() ?? '',
      secondaryText: json['secondary_text']?.toString().trim() ?? '',
    );
  }

  static List<AddressSuggestion> listFromResponse(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! List) return const [];

    return data
        .map(JsonParsers.asMap)
        .whereType<Map<String, dynamic>>()
        .map(AddressSuggestion.fromJson)
        .where((item) => item.placeId.isNotEmpty)
        .toList(growable: false);
  }
}

class ResolvedAddress {
  const ResolvedAddress({
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.placeId,
  });

  final String address;
  final double latitude;
  final double longitude;
  final String placeId;

  factory ResolvedAddress.fromResponse(Map<String, dynamic> json) {
    final data = JsonParsers.asMap(json['data']) ?? json;
    return ResolvedAddress(
      address: data['address']?.toString().trim() ?? '',
      latitude: JsonParsers.asDouble(data['latitude']),
      longitude: JsonParsers.asDouble(data['longitude']),
      placeId: data['place_id']?.toString() ?? '',
    );
  }
}
