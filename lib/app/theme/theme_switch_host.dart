import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Circular reveal used when the theme changes, matching Seven Cars.
class ThemeSwitchHost extends StatefulWidget {
  const ThemeSwitchHost({
    super.key,
    required this.child,
  });

  final Widget child;

  static ThemeSwitchHostState? of(BuildContext context) {
    return context.findAncestorStateOfType<ThemeSwitchHostState>();
  }

  @override
  State<ThemeSwitchHost> createState() => ThemeSwitchHostState();
}

class ThemeSwitchHostState extends State<ThemeSwitchHost>
    with SingleTickerProviderStateMixin {
  final _boundaryKey = GlobalKey();

  late final AnimationController _controller;
  ui.Image? _snapshot;
  Offset _origin = Offset.zero;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _snapshot?.dispose();
          setState(() {
            _snapshot = null;
            _busy = false;
          });
        }
      });
  }

  @override
  void dispose() {
    _snapshot?.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> switchTheme({
    required Offset origin,
    required VoidCallback apply,
  }) async {
    if (_busy) return;
    _busy = true;

    final boundary = _boundaryKey.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;
    if (boundary == null || !boundary.hasSize) {
      apply();
      _busy = false;
      return;
    }

    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    late final ui.Image image;
    try {
      image = await boundary.toImage(pixelRatio: pixelRatio);
    } catch (_) {
      apply();
      _busy = false;
      return;
    }
    if (!mounted) {
      image.dispose();
      _busy = false;
      return;
    }

    setState(() {
      _snapshot?.dispose();
      _snapshot = image;
      _origin = origin;
    });

    apply();
    await _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          key: _boundaryKey,
          child: widget.child,
        ),
        if (_snapshot != null)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final size = MediaQuery.sizeOf(context);
                  final t = Curves.easeInOutCubic.transform(_controller.value);
                  final maxRadius = _maxRadius(size, _origin);
                  return ClipPath(
                    clipper: _CircleHoleClipper(
                      origin: _origin,
                      radius: maxRadius * t,
                    ),
                    child: RawImage(
                      image: _snapshot,
                      fit: BoxFit.fill,
                      width: size.width,
                      height: size.height,
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  double _maxRadius(Size size, Offset origin) {
    final corners = [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ];
    var maxDistance = 0.0;
    for (final corner in corners) {
      maxDistance = math.max(maxDistance, (corner - origin).distance);
    }
    return maxDistance;
  }
}

class _CircleHoleClipper extends CustomClipper<Path> {
  const _CircleHoleClipper({
    required this.origin,
    required this.radius,
  });

  final Offset origin;
  final double radius;

  @override
  Path getClip(Size size) {
    return Path()
      ..addRect(Offset.zero & size)
      ..addOval(Rect.fromCircle(center: origin, radius: radius))
      ..fillType = PathFillType.evenOdd;
  }

  @override
  bool shouldReclip(_CircleHoleClipper oldClipper) {
    return oldClipper.origin != origin || oldClipper.radius != radius;
  }
}
