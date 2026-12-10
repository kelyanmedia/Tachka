import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/maps/geo_point.dart';
import '../providers/delivery_methods_provider.dart';

/// Coordinates for an address typed by hand, via the backend's address
/// search (`/addresses/suggestions` → `/addresses/resolve`). Yandex prices
/// delivery by coordinates, so an edited street must move the point too.
Future<GeoPoint?> geocodeAddressText(
  WidgetRef ref, {
  required String street,
  required String city,
}) async {
  final query = [street.trim(), city.trim()]
      .where((part) => part.isNotEmpty)
      .join(', ');
  if (query.length < 3) return null;
  try {
    final repository = ref.read(ordersRepositoryProvider);
    final suggestions = await repository.fetchAddressSuggestions(query);
    if (suggestions.isEmpty) return null;
    final resolved = await repository.resolveAddress(suggestions.first.placeId);
    final lat = resolved.latitude;
    final lng = resolved.longitude;
    if (lat == null || lng == null) return null;
    return GeoPoint(latitude: lat, longitude: lng);
  } catch (_) {
    return null;
  }
}
