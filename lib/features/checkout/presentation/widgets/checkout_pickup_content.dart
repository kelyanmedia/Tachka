import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../core/maps/geo_point.dart';

class CheckoutPickupContent extends StatefulWidget {
  const CheckoutPickupContent({
    super.key,
    required this.point,
    required this.address,
    this.onOpenMap,
  });

  final GeoPoint point;
  final String address;
  final VoidCallback? onOpenMap;

  @override
  State<CheckoutPickupContent> createState() => _CheckoutPickupContentState();
}

class _CheckoutPickupContentState extends State<CheckoutPickupContent> {
  static const _accentColor = Color(0xFFC09360);
  static const _mapHeight = 160.0;
  static const _mapRadius = 12.0;
  static const _mapZoom = 16.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  GoogleMapController? _controller;

  @override
  void didUpdateWidget(covariant CheckoutPickupContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.point != widget.point) {
      _moveToPoint();
    }
  }

  Future<void> _moveToPoint() async {
    final controller = _controller;
    if (controller == null) return;

    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(_latLng(widget.point), _mapZoom),
    );
  }

  Future<void> _zoomBy(double delta) async {
    final controller = _controller;
    if (controller == null) return;

    final zoom = await controller.getZoomLevel();
    final nextZoom = (zoom + delta).clamp(5.0, 20.0);
    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(_latLng(widget.point), nextZoom),
    );
  }

  LatLng _latLng(GeoPoint point) {
    return LatLng(point.latitude, point.longitude);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: widget.onOpenMap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_mapRadius),
            child: SizedBox(
              height: _mapHeight,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  IgnorePointer(
                    child: GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: _latLng(widget.point),
                        zoom: _mapZoom,
                      ),
                      zoomGesturesEnabled: false,
                      scrollGesturesEnabled: false,
                      rotateGesturesEnabled: false,
                      tiltGesturesEnabled: false,
                      zoomControlsEnabled: false,
                      myLocationButtonEnabled: false,
                      onMapCreated: (controller) {
                        _controller = controller;
                      },
                    ),
                  ),
                  const IgnorePointer(
                    child: Align(
                      alignment: Alignment(0, -0.12),
                      child: Icon(
                        Icons.location_on,
                        color: Color(0xFFE53935),
                        size: 40,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Column(
                      children: [
                        _MapZoomButton(
                          icon: Icons.remove,
                          onTap: () => _zoomBy(-1),
                        ),
                        const SizedBox(height: 6),
                        _MapZoomButton(
                          icon: Icons.add,
                          onTap: () => _zoomBy(1),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: palette.chipBackground,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.location_on_outlined,
                color: _accentColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'checkout.address_label'.tr(),
                    textHeightBehavior: _textHeightBehavior,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: palette.subtitle,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.address,
                    textHeightBehavior: _textHeightBehavior,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: palette.title,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MapZoomButton extends StatelessWidget {
  const _MapZoomButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(8),
      elevation: 1,
      shadowColor: const Color(0x1A000000),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            icon,
            size: 20,
            color: palette.title,
          ),
        ),
      ),
    );
  }
}
