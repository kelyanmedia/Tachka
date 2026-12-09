import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../core/widgets/app_back_arrow.dart';
import '../../../../core/widgets/page_loading_shimmer.dart';

import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../data/models/create_order_result.dart';
import '../providers/created_order_provider.dart';

const _nightMapStyle = '''
[
  {"elementType":"geometry","stylers":[{"color":"#1d1d1d"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#8a8a8a"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#1d1d1d"}]},
  {"featureType":"road","elementType":"geometry","stylers":[{"color":"#2c2c2c"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#0e0e0e"}]}
]
''';

class OrderTrackingScreen extends ConsumerStatefulWidget {
  const OrderTrackingScreen({
    super.key,
    required this.orderId,
  });

  final String orderId;

  static const accent = Color(0xFFFFD59E);
  static const sheetColor = AppColors.grey1000;
  static const stepInactive = Color(0xFF212121);
  static const stepInactiveIcon = Color(0xFF8E8E93);
  static const sheetRadius = 28.0;
  static const stepSize = 48.0;
  static const connectorHeight = 16.0;
  static const etaBadgeSize = 64.0;

  @override
  ConsumerState<OrderTrackingScreen> createState() =>
      _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends ConsumerState<OrderTrackingScreen> {
  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final orderAsync = ref.watch(createdOrderProvider(widget.orderId));

    return Scaffold(
      backgroundColor: Colors.black,
      body: orderAsync.when(
        loading: () => const PageLoadingShimmer.article(),
        error: (_, _) => Center(
          child: Text(
            'orders.not_found'.tr(),
            style: TextStyle(color: palette.title),
          ),
        ),
        data: (order) {
          if (order == null) {
            return Center(
              child: Text(
                'orders.not_found'.tr(),
                style: TextStyle(color: palette.title),
              ),
            );
          }

          final steps = _resolveSteps(order);
          final activeIndex = _activeStepIndex(steps);
          final statusTitle = order.status.label.trim().isNotEmpty
              ? order.status.label.trim()
              : 'orders.tracking_status_on_the_way'.tr();
          final subtitle = _subtitleFor(order);
          final routePoints = _routePoints(order);

          return Stack(
            fit: StackFit.expand,
            children: [
              GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: routePoints.isEmpty
                      ? const LatLng(41.311081, 69.279737)
                      : routePoints.first,
                  zoom: 14.5,
                ),
                polylines: _routeLine(routePoints),
                markers: _carMarker(order, routePoints),
                style: _nightMapStyle,
                zoomControlsEnabled: false,
                myLocationButtonEnabled: false,
                onMapCreated: (controller) => _fitRoute(controller, routePoints),
              ),
              // ETA badge overlay (design); hide when no ETA text available.
              if (_etaLabel(order) != null)
                Positioned(
                  top: topPadding + 120,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: _EtaBadge(label: _etaLabel(order)!),
                  ),
                ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  color: Colors.transparent,
                  padding: EdgeInsets.fromLTRB(16, topPadding + 8, 16, 14),
                  child: Row(
                    children: [
                      AppBackButton(
                        onPressed: () => context.pop(),
                        color: Colors.white,
                      ),
                      Expanded(
                        child: Text(
                          'orders.order_number'.tr(
                            namedArgs: {
                              'number': order.orderNumber.trim().isNotEmpty
                                  ? order.orderNumber.trim()
                                  : widget.orderId,
                            },
                          ),
                          textHeightBehavior: _textHeightBehavior,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0,
                            height: 1,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _TrackingSheet(
                  statusTitle: statusTitle,
                  subtitle: subtitle,
                  steps: steps,
                  activeIndex: activeIndex,
                  bottomInset: bottomPadding,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<LatLng> _routePoints(CreatedOrder order) {
    if (order.route.length >= 2) {
      return [
        for (final point in order.route)
          LatLng(point.latitude, point.longitude),
      ];
    }

    final courier = order.courierLocation;
    if (courier != null) {
      return [LatLng(courier.latitude, courier.longitude)];
    }

    return const [];
  }

  Set<Polyline> _routeLine(List<LatLng> route) {
    if (route.length < 2) return const {};
    return {
      Polyline(
        polylineId: const PolylineId('tracking_route'),
        points: route,
        color: OrderTrackingScreen.accent,
        width: 6,
      ),
    };
  }

  Set<Marker> _carMarker(CreatedOrder order, List<LatLng> route) {
    final courier = order.courierLocation;
    final carPoint = courier != null
        ? LatLng(courier.latitude, courier.longitude)
        : (route.isNotEmpty ? route.last : null);
    if (carPoint == null) return const {};
    return {
      Marker(
        markerId: const MarkerId('tracking_car'),
        position: carPoint,
        icon: BitmapDescriptor.defaultMarker,
      ),
    };
  }

  Future<void> _fitRoute(
    GoogleMapController controller,
    List<LatLng> points,
  ) async {
    if (points.isEmpty) return;
    if (points.length == 1) {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(points.first, 14.5),
      );
      return;
    }

    var minLat = points.first.latitude;
    var maxLat = points.first.latitude;
    var minLon = points.first.longitude;
    var maxLon = points.first.longitude;
    for (final point in points.skip(1)) {
      minLat = minLat < point.latitude ? minLat : point.latitude;
      maxLat = maxLat > point.latitude ? maxLat : point.latitude;
      minLon = minLon < point.longitude ? minLon : point.longitude;
      maxLon = maxLon > point.longitude ? maxLon : point.longitude;
    }

    if (minLat == maxLat && minLon == maxLon) {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(points.first, 14.5),
      );
      return;
    }

    await controller.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLon),
          northeast: LatLng(maxLat, maxLon),
        ),
        64,
      ),
    );
  }

  List<_TrackingStepUi> _resolveSteps(CreatedOrder order) {
    // Always show the 4 design steps; API only drives which are active.
    final defaults = <(String, String?, IconData)>[
      ('orders.tracking_step_created', null, Icons.schedule_rounded),
      (
        'orders.tracking_step_packing',
        ResIcons.trackingStepTrolley,
        Icons.shopping_cart_outlined,
      ),
      (
        'orders.tracking_step_shipping',
        ResIcons.trackingStepTruck,
        Icons.local_shipping_outlined,
      ),
      (
        'orders.tracking_step_delivered',
        ResIcons.trackingStepPackage,
        Icons.inventory_2_outlined,
      ),
    ];

    final activeCount = _activeCountFor(order);
    final apiSteps = order.tracking;

    return [
      for (var i = 0; i < defaults.length; i++)
        _TrackingStepUi(
          title: i < apiSteps.length && apiSteps[i].title.trim().isNotEmpty
              ? apiSteps[i].title.trim()
              : defaults[i].$1.tr(),
          assetPath: defaults[i].$2,
          fallbackIcon: defaults[i].$3,
          isActive: i < activeCount,
          reachedAt: i < apiSteps.length ? apiSteps[i].reachedAt : '',
        ),
    ];
  }

  int _activeCountFor(CreatedOrder order) {
    final apiSteps = order.tracking;
    if (apiSteps.isNotEmpty) {
      var count = 0;
      final limit = apiSteps.length < 4 ? apiSteps.length : 4;
      for (var i = 0; i < limit; i++) {
        final step = apiSteps[i];
        if (step.isActive || step.reachedAt.trim().isNotEmpty) {
          count = i + 1;
        }
      }
      if (count > 0) return count;
    }

    final status = order.status.value.trim().toLowerCase();
    final label = order.status.label.trim().toLowerCase();
    final raw = '$status $label';

    if (raw.contains('cancel') || raw.contains('отмен')) return 1;
    if (raw.contains('deliver') ||
        raw.contains('доставлен') ||
        raw.contains('complet') ||
        raw.contains('done')) {
      return 4;
    }
    if (raw.contains('ship') ||
        raw.contains('transit') ||
        raw.contains('в пути') ||
        raw.contains('on the way') ||
        raw.contains('delivery')) {
      return 3;
    }
    if (raw.contains('process') ||
        raw.contains('pack') ||
        raw.contains('progress') ||
        raw.contains('сбор')) {
      return 2;
    }
    if (raw.contains('new') ||
        raw.contains('pending') ||
        raw.contains('confirm') ||
        raw.contains('paid') ||
        raw.contains('новый')) {
      return 1;
    }

    return 1;
  }

  int _activeStepIndex(List<_TrackingStepUi> steps) {
    var last = -1;
    for (var i = 0; i < steps.length; i++) {
      if (steps[i].isActive) last = i;
    }
    return last < 0 ? 0 : last;
  }

  String? _subtitleFor(CreatedOrder order) {
    final date = _arrivalDate(order);
    final trackingNumber = order.trackingNumber.trim();
    if (date == null) {
      return trackingNumber.isEmpty ? null : trackingNumber;
    }

    final arrival = 'orders.tracking_arrive_by'.tr(
      namedArgs: {
        'date': DateFormat('d MMMM', context.locale.toString()).format(date),
      },
    );
    if (trackingNumber.isEmpty) return arrival;
    return '$arrival · $trackingNumber';
  }

  /// Arrival date for the subtitle. Only real API dates — no fake +2 days.
  DateTime? _arrivalDate(CreatedOrder order) {
    return order.arrivalAtDate;
  }

  String? _etaLabel(CreatedOrder order) {
    final fromApi = order.etaLabel.trim();
    if (fromApi.isNotEmpty) return fromApi;

    final minutes = order.etaMinutes;
    if (minutes == null || minutes <= 0) return null;

    if (minutes >= 60) {
      final hours = (minutes / 60).round();
      return 'orders.tracking_eta_hours'.tr(
        namedArgs: {'hours': '$hours'},
      );
    }

    return 'orders.tracking_eta_minutes'.tr(
      namedArgs: {'minutes': '$minutes'},
    );
  }
}

class _TrackingStepUi {
  const _TrackingStepUi({
    required this.title,
    required this.fallbackIcon,
    required this.isActive,
    this.assetPath,
    this.reachedAt = '',
  });

  final String title;
  final String? assetPath;
  final IconData fallbackIcon;
  final bool isActive;
  final String reachedAt;
}

class _EtaBadge extends StatelessWidget {
  const _EtaBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: OrderTrackingScreen.etaBadgeSize,
      height: OrderTrackingScreen.etaBadgeSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.black,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          height: 1.1,
        ),
      ),
    );
  }
}

class _TrackingSheet extends StatelessWidget {
  const _TrackingSheet({
    required this.statusTitle,
    required this.subtitle,
    required this.steps,
    required this.activeIndex,
    required this.bottomInset,
  });

  final String statusTitle;
  final String? subtitle;
  final List<_TrackingStepUi> steps;
  final int activeIndex;
  final double bottomInset;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 22),
      decoration: const BoxDecoration(
        color: OrderTrackingScreen.sheetColor,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(OrderTrackingScreen.sheetRadius),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            statusTitle,
            textHeightBehavior: _textHeightBehavior,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
              height: 1.1,
              color: Colors.white,
            ),
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              subtitle!,
              textHeightBehavior: _textHeightBehavior,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                letterSpacing: 0,
                height: 1.3,
                color: Color(0xFFA0A0A0),
              ),
            ),
          ],
          const SizedBox(height: 20),
          _TrackingStepper(steps: steps, activeIndex: activeIndex),
        ],
      ),
    );
  }
}

class _TrackingStepper extends StatelessWidget {
  const _TrackingStepper({
    required this.steps,
    required this.activeIndex,
  });

  final List<_TrackingStepUi> steps;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) return const SizedBox.shrink();

    final count = steps.length;

    return SizedBox(
      height: OrderTrackingScreen.stepSize,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Track spans full content width (circle center to center).
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: OrderTrackingScreen.stepSize / 2,
            ),
            child: Row(
              children: [
                for (var i = 0; i < count - 1; i++)
                  Expanded(
                    child: Container(
                      height: i < activeIndex
                          ? OrderTrackingScreen.connectorHeight
                          : 4,
                      decoration: BoxDecoration(
                        color: i < activeIndex
                            ? OrderTrackingScreen.accent
                            : OrderTrackingScreen.stepInactive,
                        borderRadius: BorderRadius.circular(
                          OrderTrackingScreen.connectorHeight / 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < count; i++) ...[
                if (i > 0) const Spacer(),
                _StepCircle(
                  assetPath: steps[i].assetPath,
                  fallbackIcon: steps[i].fallbackIcon,
                  active: i <= activeIndex,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _StepCircle extends StatelessWidget {
  const _StepCircle({
    required this.fallbackIcon,
    required this.active,
    this.assetPath,
  });

  final String? assetPath;
  final IconData fallbackIcon;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final iconColor =
        active ? Colors.black : OrderTrackingScreen.stepInactiveIcon;

    return Container(
      width: OrderTrackingScreen.stepSize,
      height: OrderTrackingScreen.stepSize,
      decoration: BoxDecoration(
        color: active
            ? OrderTrackingScreen.accent
            : OrderTrackingScreen.stepInactive,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: assetPath == null
          ? Icon(fallbackIcon, size: 22, color: iconColor)
          : ColorFiltered(
              colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
              child: Image.asset(
                assetPath!,
                width: 22,
                height: 22,
                fit: BoxFit.contain,
              ),
            ),
    );
  }
}
