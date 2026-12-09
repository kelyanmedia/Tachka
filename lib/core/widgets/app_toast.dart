import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/router/app_navigator.dart';
import '../../app/theme/app_colors.dart';

/// Overlay toasts — same floating pill as “added to cart”.
abstract final class AppToast {
  static OverlayEntry? _current;
  static Timer? _timer;

  static const _duration = Duration(milliseconds: 1500);
  static const _pillDuration = Duration(milliseconds: 2200);
  static const _animDuration = Duration(milliseconds: 220);

  static void showSuccess(
    BuildContext context, {
    required String title,
    required String subtitle,
    Duration duration = _duration,
  }) {
    showPill(
      context,
      message: _join(title, subtitle),
      duration: duration,
    );
  }

  static void showError(
    BuildContext context, {
    required String title,
    required String subtitle,
    Duration duration = _duration,
  }) {
    showPill(
      context,
      message: _join(title, subtitle),
      duration: duration,
    );
  }

  static String _join(String title, String subtitle) {
    final head = title.trim();
    final tail = subtitle.trim();
    if (head.isEmpty) return tail;
    if (tail.isEmpty) return head;
    return '$head. $tail';
  }

  /// Floating pill above the bottom nav — no dimming barrier.
  static void showPill(
    BuildContext context, {
    required String message,
    double bottom = 24,
    Duration duration = _pillDuration,
  }) {
    final overlay = rootNavigatorKey.currentState?.overlay ??
        Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    final safeBottom = MediaQuery.maybeViewPaddingOf(context)?.bottom ?? 0;
    final resolvedBottom = bottom > 24 ? bottom : safeBottom + 88;

    _dismiss();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            Positioned(
              left: 24,
              right: 24,
              bottom: resolvedBottom,
              child: Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: _animDuration,
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, (1 - value) * 16),
                        child: child,
                      ),
                    );
                  },
                  child: GestureDetector(
                    onTap: _dismiss,
                    child: _AppPillToast(message: message),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    _current = entry;
    overlay.insert(entry);
    _timer = Timer(duration, _dismiss);
  }

  /// Legacy plain message helper — same pill as add-to-cart.
  static void show(BuildContext context, String message) {
    showPill(context, message: message);
  }

  static void _dismiss() {
    _timer?.cancel();
    _timer = null;
    _current?.remove();
    _current = null;
  }
}

class _AppPillToast extends StatelessWidget {
  const _AppPillToast({required this.message});

  final String message;

  static const _fill = Color(0xE61A1A1A);
  static const _iconSize = 22.0;
  static const _checkSize = 14.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 18, 10),
        decoration: BoxDecoration(
          color: _fill,
          borderRadius: BorderRadius.circular(100),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 16,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: _iconSize,
              height: _iconSize,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.success200,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: _checkSize,
                  color: AppColors.white,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textHeightBehavior: _textHeightBehavior,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  height: 1.15,
                  color: AppColors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
