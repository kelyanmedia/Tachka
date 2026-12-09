import '../../../../core/maps/geo_point.dart';

class SelectedMapLocation {
  const SelectedMapLocation({
    required this.point,
    required this.address,
  });

  final GeoPoint point;
  final String address;

  static const defaultPickupPoint = GeoPoint(
    latitude: 41.311081,
    longitude: 69.279737,
  );
}
