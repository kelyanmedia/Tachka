import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../../auth/presentation/widgets/registration_success_sheet.dart';
import '../widgets/main_bottom_nav.dart';
import '../../../home/presentation/widgets/registration_success_notification_overlay.dart';

class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  static const _exitConfirmWindow = Duration(seconds: 2);
  static const _sameGestureWindow = Duration(milliseconds: 600);
  static const _deviceChannel = MethodChannel('uz.carpro.app/device');

  DateTime? _lastHomeBackAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _presentRegistrationSuccessIfNeeded();
      });
    });
  }

  void _presentRegistrationSuccessIfNeeded() {
    if (!mounted) return;
    if (!ref.read(pendingRegistrationSuccessProvider)) return;

    ref.read(pendingRegistrationSuccessProvider.notifier).state = false;
    RegistrationSuccessSheet.show();
  }

  int _indexFromLocation(String location) {
    if (location.startsWith(RouteNames.catalog)) return 1;
    if (location.startsWith('/category/')) return 1;
    if (location.startsWith('/brand/')) return 1;
    if (location.startsWith(RouteNames.wishlist)) return 2;
    if (location.startsWith(RouteNames.cart)) return 3;
    if (location.startsWith(RouteNames.profile)) return 4;
    return 0;
  }

  Future<void> _moveAppToBackground() async {
    try {
      await _deviceChannel.invokeMethod<void>('moveToBackground');
    } catch (_) {
      // Never SystemNavigator.pop on Samsung — it can kill the task.
    }
  }

  void _onSystemBack(int currentIndex) {
    // Samsung often delivers back twice, or back-to-close-keyboard + pop.
    if (MediaQuery.viewInsetsOf(context).bottom > 0) {
      FocusManager.instance.primaryFocus?.unfocus();
      return;
    }

    if (currentIndex != 0) {
      _lastHomeBackAt = null;
      context.go(RouteNames.home);
      return;
    }

    final now = DateTime.now();
    final last = _lastHomeBackAt;
    if (last != null && now.difference(last) < _sameGestureWindow) {
      return;
    }

    if (last != null && now.difference(last) <= _exitConfirmWindow) {
      _lastHomeBackAt = null;
      unawaited(_moveAppToBackground());
      return;
    }

    _lastHomeBackAt = now;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('common.press_back_again'.tr()),
          duration: _exitConfirmWindow,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(pendingRegistrationSuccessProvider, (previous, next) {
      if (!next) return;
      ref.read(pendingRegistrationSuccessProvider.notifier).state = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        RegistrationSuccessSheet.show();
      });
    });

    final location = GoRouterState.of(context).uri.toString();
    final currentIndex = _indexFromLocation(location);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _onSystemBack(currentIndex);
      },
      child: Scaffold(
        backgroundColor: context.scaffoldFill,
        extendBody: true,
        // Keep the floating tab bar on the screen bottom. Resizing for the
        // keyboard lifts it together with the search field.
        resizeToAvoidBottomInset: false,
        body: Stack(
          clipBehavior: Clip.none,
          children: [
            widget.child,
            const RegistrationSuccessNotificationOverlay(),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: MainBottomNav(currentIndex: currentIndex, onTap: (_) {}),
            ),
          ],
        ),
      ),
    );
  }
}
