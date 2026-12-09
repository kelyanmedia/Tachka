import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_primary_button.dart';
import '../../../../core/maps/geo_point.dart';
import '../../../../core/widgets/app_page_header.dart';
import '../models/map_picker_payload.dart';
import '../models/selected_map_location.dart';
import '../utils/map_geocoder.dart';

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({
    super.key,
    required this.initialPoint,
    this.initialAddress,
    this.confirmLabelKey = 'checkout.map_confirm',
  });

  final GeoPoint initialPoint;
  final String? initialAddress;
  final String confirmLabelKey;

  factory MapPickerScreen.fromPayload(MapPickerPayload payload) {
    return MapPickerScreen(
      initialPoint: payload.initialPoint,
      initialAddress: payload.initialAddress,
      confirmLabelKey: payload.confirmLabelKey,
    );
  }

  static Future<SelectedMapLocation?> open({
    required BuildContext context,
    required GeoPoint initialPoint,
    String? initialAddress,
    String confirmLabelKey = 'checkout.map_confirm',
  }) {
    return context.push<SelectedMapLocation>(
      RouteNames.mapPicker,
      extra: MapPickerPayload(
        initialPoint: initialPoint,
        initialAddress: initialAddress,
        confirmLabelKey: confirmLabelKey,
      ),
    );
  }

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  static const _accentColor = Color(0xFFC09360);

  GoogleMapController? _mapController;
  late GeoPoint _selectedPoint;
  String? _address;
  bool _isResolvingAddress = false;
  bool _isLocating = false;
  bool _isConfirming = false;
  Timer? _debounce;
  Future<void>? _resolveAddressTask;

  @override
  void initState() {
    super.initState();
    _selectedPoint = widget.initialPoint;
    _address = widget.initialAddress;
    if (widget.initialAddress == null ||
        widget.initialAddress!.trim().isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _resolveAddress();
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _resolveAddress() {
    return _resolveAddressTask ??= _resolveAddressImpl().whenComplete(() {
      _resolveAddressTask = null;
    });
  }

  Future<void> _resolveAddressImpl() async {
    setState(() => _isResolvingAddress = true);

    try {
      final address = await MapGeocoder.resolveAddress(_selectedPoint);
      if (!mounted) return;
      setState(() {
        _address = address;
        _isResolvingAddress = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isResolvingAddress = false);
    }
  }

  void _onCameraMove(CameraPosition position) {
    _selectedPoint = GeoPoint(
      latitude: position.target.latitude,
      longitude: position.target.longitude,
    );
  }

  void _onCameraIdle() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _resolveAddress);
  }

  Future<void> _goToMyLocation() async {
    if (_isLocating) return;
    final controller = _mapController;
    if (controller == null) return;

    setState(() => _isLocating = true);
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('checkout.map_location_permission_denied'.tr()),
          ),
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition();
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(position.latitude, position.longitude),
          16,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('checkout.map_location_unavailable'.tr())),
      );
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  Future<void> _confirmSelection() async {
    if (_isConfirming) return;
    setState(() => _isConfirming = true);

    try {
      _debounce?.cancel();
      await _resolveAddress();
      if (!mounted) return;

      final resolved = _address?.trim();
      if (resolved == null ||
          resolved.isEmpty ||
          MapGeocoder.looksLikeCoordinates(resolved)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('checkout.map_address_not_found'.tr())),
        );
        return;
      }

      context.pop(
        SelectedMapLocation(
          point: _selectedPoint,
          address: resolved,
        ),
      );
    } finally {
      if (mounted) setState(() => _isConfirming = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final fieldColor = isDark ? palette.chipBackground : Colors.white;
    final labelColor = isDark ? palette.subtitle : const Color(0xFF7F7F7F);
    final initial = widget.initialPoint;

    return Scaffold(
      backgroundColor: context.scaffoldFill,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTelegramNavBar(
            title: 'checkout.select_on_map'.tr(),
          ),
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: LatLng(initial.latitude, initial.longitude),
                    zoom: 16,
                  ),
                  gestureRecognizers: {
                    Factory<OneSequenceGestureRecognizer>(
                      () => EagerGestureRecognizer(),
                    ),
                  },
                  zoomControlsEnabled: false,
                  myLocationButtonEnabled: false,
                  myLocationEnabled: false,
                  onMapCreated: (controller) => _mapController = controller,
                  onCameraMove: _onCameraMove,
                  onCameraIdle: _onCameraIdle,
                ),
                const IgnorePointer(child: _MapPickerPin()),
                Positioned(
                  top: 12,
                  left: 16,
                  right: 16,
                  child: PointerInterceptor(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: fieldColor,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: isDark
                            ? null
                            : const [
                                BoxShadow(
                                  color: Color(0x1A000000),
                                  blurRadius: 12,
                                  offset: Offset(0, 4),
                                ),
                              ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: _isResolvingAddress
                            ? Row(
                                children: [
                                  const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: _accentColor,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'checkout.map_resolving_address'.tr(),
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: labelColor,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Text(
                                _address ?? 'checkout.map_move_to_select'.tr(),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: _address == null
                                      ? FontWeight.w400
                                      : FontWeight.w500,
                                  color: _address == null
                                      ? labelColor
                                      : palette.title,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: PointerInterceptor(
                    child: Material(
                      color: palette.surface,
                      elevation: 2,
                      shadowColor: Colors.black26,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: _isLocating ? null : _goToMyLocation,
                        customBorder: const CircleBorder(),
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: Center(
                            child: _isLocating
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: _accentColor,
                                    ),
                                  )
                                : Icon(
                                    Icons.my_location_rounded,
                                    size: 24,
                                    color: palette.title,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          PointerInterceptor(
            child: Padding(
              padding: EdgeInsets.fromLTRB(32, 12, 32, bottomPadding + 16),
              child: AppPrimaryButton(
                onPressed: _confirmSelection,
                enabled: !_isConfirming,
                backgroundColor: _accentColor,
                child: _isConfirming
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(widget.confirmLabelKey.tr()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPickerPin extends StatelessWidget {
  const _MapPickerPin();

  static const _pinSize = 42.0;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -_pinSize / 2),
      child: const Icon(
        Icons.location_on,
        color: Color(0xFFE53935),
        size: _pinSize,
      ),
    );
  }
}
