import 'package:geocoding/geocoding.dart';

import '../../../../core/maps/geo_point.dart';

class MapGeocoder {
  const MapGeocoder._();

  static Future<String?> resolveAddress(GeoPoint point) async {
    try {
      final marks = await placemarkFromCoordinates(
        point.latitude,
        point.longitude,
      );
      if (marks.isEmpty) return null;
      return _format(marks.first);
    } catch (_) {
      return null;
    }
  }

  static bool looksLikeCoordinates(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    return RegExp(
      r'^-?\d+(?:\.\d+)?\s*,\s*-?\d+(?:\.\d+)?$',
    ).hasMatch(trimmed);
  }

  static String? _format(Placemark mark) {
    final parts = <String>[
      if ((mark.street ?? '').trim().isNotEmpty) mark.street!.trim(),
      if ((mark.subLocality ?? '').trim().isNotEmpty) mark.subLocality!.trim(),
      if ((mark.locality ?? '').trim().isNotEmpty) mark.locality!.trim(),
      if ((mark.administrativeArea ?? '').trim().isNotEmpty)
        mark.administrativeArea!.trim(),
    ];
    final unique = <String>[];
    for (final part in parts) {
      if (!unique.contains(part)) unique.add(part);
    }
    if (unique.isEmpty) return null;
    return unique.join(', ');
  }
}
