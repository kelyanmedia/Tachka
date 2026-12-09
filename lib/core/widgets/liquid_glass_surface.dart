import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Cylindrical glass for [MainBottomNav] only.
class LiquidGlassSurface extends StatefulWidget {
  const LiquidGlassSurface({
    super.key,
    required this.borderRadius,
    required this.child,
    required this.size,
    this.isDark = false,
  });

  final BorderRadius borderRadius;
  final Widget child;
  final Size size;
  final bool isDark;

  static const blurSigma = 20.0;
  static const refraction = 0.42;
  static const shaderAsset = 'shaders/liquid_glass_nav.frag';

  @override
  State<LiquidGlassSurface> createState() => _LiquidGlassSurfaceState();
}

class _LiquidGlassSurfaceState extends State<LiquidGlassSurface> {
  FragmentShader? _shader;

  @override
  void initState() {
    super.initState();
    _loadShader();
  }

  Future<void> _loadShader() async {
    if (_lightweight || !ImageFilter.isShaderFilterSupported) return;
    try {
      final program = await FragmentProgram.fromAsset(
        LiquidGlassSurface.shaderAsset,
      );
      if (!mounted) return;
      setState(() => _shader = program.fragmentShader());
    } catch (_) {
      // Keep matrix+blur fallback.
    }
  }

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  /// Android re-blurs the backdrop on every frame the page under the bar
  /// moves (tab slide, scroll). The refraction shader and the magnify
  /// matrix each add a full extra pass there, so Android gets a plain blur.
  static bool get _lightweight =>
      defaultTargetPlatform == TargetPlatform.android;

  late final ImageFilter _androidFilter = ImageFilter.blur(
    sigmaX: LiquidGlassSurface.blurSigma,
    sigmaY: LiquidGlassSurface.blurSigma,
    tileMode: TileMode.decal,
  );

  ImageFilter get _filter {
    if (_lightweight) return _androidFilter;
    final shader = _shader;
    if (shader != null && ImageFilter.isShaderFilterSupported) {
      shader.setFloat(2, LiquidGlassSurface.refraction);
      shader.setFloat(3, widget.size.width);
      shader.setFloat(4, widget.size.height);
      return ImageFilter.compose(
        inner: ImageFilter.shader(shader),
        outer: ImageFilter.blur(
          sigmaX: 12.0,
          sigmaY: 12.0,
          tileMode: TileMode.decal,
        ),
      );
    }

    final cx = widget.size.width / 2;
    final cy = widget.size.height / 2;
    final matrix = Matrix4.identity()
      ..translateByDouble(cx, cy, 0, 1)
      ..scaleByDouble(1.10, 1.10, 1, 1)
      ..translateByDouble(-cx, -cy, 0, 1);
    return ImageFilter.compose(
      inner: ImageFilter.matrix(
        matrix.storage,
        filterQuality: FilterQuality.medium,
      ),
      outer: ImageFilter.blur(
        sigmaX: LiquidGlassSurface.blurSigma,
        sigmaY: LiquidGlassSurface.blurSigma,
        tileMode: TileMode.decal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius.topLeft.x;
    final isDark = widget.isDark;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: widget.borderRadius,
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, isDark ? 0.32 : 0.12),
            offset: const Offset(0, 5),
            blurRadius: radius.clamp(12.0, 28.0),
            spreadRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: widget.borderRadius,
        clipBehavior: Clip.antiAlias,
        child: ClipRect(
          child: BackdropFilter(
            filter: _filter,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(
                    color: isDark
                        ? const Color.fromRGBO(22, 22, 24, 0.74)
                        : const Color.fromRGBO(255, 255, 255, 0.62),
                  ),
                ),
                widget.child,
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _GlassRimPainter(
                        borderRadius: radius,
                        isDark: isDark,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassRimPainter extends CustomPainter {
  const _GlassRimPainter({required this.borderRadius, required this.isDark});

  final double borderRadius;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    const strokeWidth = 1.5;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(strokeWidth / 2),
      Radius.circular(
        (borderRadius - strokeWidth / 2).clamp(0.0, borderRadius),
      ),
    );
    final highlight = isDark ? 0.55 : 0.72;
    final fade = isDark ? 0.10 : 0.16;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.fromRGBO(255, 255, 255, highlight),
          Color.fromRGBO(255, 255, 255, fade),
          Color.fromRGBO(255, 255, 255, fade),
          Color.fromRGBO(255, 255, 255, highlight * 0.75),
        ],
        stops: const [0.0, 0.32, 0.68, 1.0],
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _GlassRimPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.isDark != isDark;
  }
}
