import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';

class AppRouteLogger {
  AppRouteLogger(this._router) {
    _lastLocation = _currentLocation();
    _router.routeInformationProvider.addListener(_onRouteChanged);

    if (kDebugMode) {
      debugPrint('[Route] → $_lastLocation');
    }
  }

  final GoRouter _router;
  late String _lastLocation;

  String _currentLocation() {
    return _router.routeInformationProvider.value.uri.toString();
  }

  void _onRouteChanged() {
    if (!kDebugMode) return;

    SchedulerBinding.instance.addPostFrameCallback((_) {
      final location = _currentLocation();
      if (location == _lastLocation) return;

      final previous = _lastLocation;
      _lastLocation = location;
      debugPrint('[Route] $previous → $location');
    });
  }

  void dispose() {
    _router.routeInformationProvider.removeListener(_onRouteChanged);
  }
}
