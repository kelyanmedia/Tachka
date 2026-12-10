import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../theme/app_dark_page_backdrop.dart';

/// Horizontal slide between bottom-navigation tabs.
///
/// A tab to the right of the current one slides in from the right edge while
/// the old tab leaves to the left, and vice versa. Every tab page gets an
/// opaque background, so a page that is still leaving (fast taps) never
/// shows through the new one.
abstract final class TabSlideTransition {
  static const duration = Duration(milliseconds: 300);
  static const curve = Curves.easeOutCubic;

  static int? _lastIndex;
  static int _direction = 1;

  /// `1` — moving to a tab on the right, `-1` — to a tab on the left.
  static int get direction => _direction;

  /// Call when the page for tab [index] is built for the current location.
  static void registerTab(int index) {
    final last = _lastIndex;
    if (last != null && last != index) {
      _direction = index > last ? 1 : -1;
    }
    _lastIndex = index;
  }

  static Widget build(Animation<double> animation, Widget child) {
    return _TabSlide(animation: animation, child: child);
  }
}

class _TabSlide extends StatefulWidget {
  const _TabSlide({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  State<_TabSlide> createState() => _TabSlideState();
}

class _TabSlideState extends State<_TabSlide> {
  /// Side the page came from: 1 = right, -1 = left.
  late final int _enterDirection = TabSlideTransition.direction;

  // Captured when the page starts leaving, so it keeps moving the same way
  // even if the user taps another tab mid-animation.
  int? _exitDirection;
  double _exitFromValue = 1;
  double _exitFromDx = 0;

  @override
  void initState() {
    super.initState();
    widget.animation.addStatusListener(_onStatus);
  }

  @override
  void didUpdateWidget(covariant _TabSlide oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation) {
      oldWidget.animation.removeStatusListener(_onStatus);
      widget.animation.addStatusListener(_onStatus);
    }
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_onStatus);
    super.dispose();
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.reverse) {
      _exitFromDx = _enterDx(widget.animation.value);
      _exitFromValue = widget.animation.value;
      _exitDirection = TabSlideTransition.direction;
    } else if (status == AnimationStatus.forward) {
      _exitDirection = null;
    }
  }

  double _enterDx(double value) {
    return _enterDirection * (1 - TabSlideTransition.curve.transform(value));
  }

  double _dx(double value) {
    final exitDirection = _exitDirection;
    if (exitDirection == null) return _enterDx(value);
    if (_exitFromValue <= 0) return -exitDirection.toDouble();
    final progress = ((_exitFromValue - value) / _exitFromValue).clamp(0.0, 1.0);
    return lerpDouble(
      _exitFromDx,
      -exitDirection.toDouble(),
      TabSlideTransition.curve.transform(progress),
    )!;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.animation,
      builder: (context, child) {
        final dx = _dx(widget.animation.value);
        if (dx == 0) return child!;
        return FractionalTranslation(
          translation: Offset(dx, 0),
          child: child,
        );
      },
      child: ColoredBox(
        color: AppDarkPageShell.fillOf(context),
        child: widget.child,
      ),
    );
  }
}
