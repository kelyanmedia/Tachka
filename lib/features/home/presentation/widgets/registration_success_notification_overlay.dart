import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_session_provider.dart';
import 'registration_success_banner.dart';

class RegistrationSuccessNotificationOverlay extends ConsumerStatefulWidget {
  const RegistrationSuccessNotificationOverlay({super.key});

  static const screenMargin = 4.0;
  static const barrierColor = Color(0x80000000);

  @override
  ConsumerState<RegistrationSuccessNotificationOverlay> createState() =>
      _RegistrationSuccessNotificationOverlayState();
}

class _RegistrationSuccessNotificationOverlayState
    extends ConsumerState<RegistrationSuccessNotificationOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
      reverseDuration: const Duration(milliseconds: 280),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      ),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(showRegistrationSuccessBannerProvider)) {
        _present();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _present() async {
    if (_isVisible) return;
    setState(() => _isVisible = true);
    await _controller.forward();
  }

  Future<void> _dismiss() async {
    if (!_isVisible) return;
    await _controller.reverse();
    if (!mounted) return;
    ref.read(showRegistrationSuccessBannerProvider.notifier).state = false;
    setState(() => _isVisible = false);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(
      showRegistrationSuccessBannerProvider,
      (previous, next) {
        if (next) {
          _present();
        }
      },
    );

    final isShown = _isVisible || _controller.isAnimating;
    final topPadding = MediaQuery.paddingOf(context).top;

    return Positioned.fill(
      child: isShown
          ? Stack(
              children: [
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: GestureDetector(
                    onTap: _dismiss,
                    behavior: HitTestBehavior.opaque,
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                      child: Container(
                        color:
                            RegistrationSuccessNotificationOverlay.barrierColor,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: topPadding +
                      RegistrationSuccessNotificationOverlay.screenMargin,
                  left: RegistrationSuccessNotificationOverlay.screenMargin,
                  right: RegistrationSuccessNotificationOverlay.screenMargin,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: RegistrationSuccessBanner(onClose: _dismiss),
                  ),
                ),
              ],
            )
          : const SizedBox.shrink(),
    );
  }
}
