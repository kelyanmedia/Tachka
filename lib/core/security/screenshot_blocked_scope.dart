import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Blocks screenshots / screen recording while [child] is on screen.
///
/// Android: [FLAG_SECURE]. iOS: secure-layer + app-switcher blur.
/// Implemented natively (no ScreenPreventerKit) so App Store archives
/// are not missing vendor dSYMs.
class ScreenshotBlockedScope extends StatefulWidget {
  const ScreenshotBlockedScope({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<ScreenshotBlockedScope> createState() => _ScreenshotBlockedScopeState();
}

class _ScreenshotBlockedScopeState extends State<ScreenshotBlockedScope> {
  static const _channel = MethodChannel('uz.carpro.app/screenshot_blocker');
  static var _activeCount = 0;

  @override
  void initState() {
    super.initState();
    _activeCount += 1;
    if (_activeCount == 1) {
      _setEnabled(true);
    }
  }

  @override
  void dispose() {
    _activeCount = (_activeCount - 1).clamp(0, 1 << 20);
    if (_activeCount == 0) {
      _setEnabled(false);
    }
    super.dispose();
  }

  Future<void> _setEnabled(bool enabled) async {
    try {
      await _channel.invokeMethod<void>(enabled ? 'enable' : 'disable');
    } catch (_) {
      // Platform channel may be unavailable in tests / unsupported hosts.
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
