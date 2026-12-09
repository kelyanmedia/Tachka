import '../../../../core/maps/geo_point.dart';

class MapPickerPayload {
  const MapPickerPayload({
    required this.initialPoint,
    this.initialAddress,
    this.confirmLabelKey = 'checkout.map_confirm',
  });

  final GeoPoint initialPoint;
  final String? initialAddress;
  final String confirmLabelKey;
}
