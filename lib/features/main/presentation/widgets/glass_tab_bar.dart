import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/widgets/liquid_glass_surface.dart';
import '../../../profile/presentation/widgets/profile_avatar.dart';

/// One tab of [GlassTabBar].
class GlassTabItem {
  const GlassTabItem({
    required this.iconAsset,
    required this.title,
    this.badge = '',
    this.imageUrl,
  });

  final String iconAsset;
  final String title;
  final String badge;

  /// When set, the tab icon is a circular photo instead of [iconAsset].
  final String? imageUrl;
}

/// Flutter port of FabBar (github.com/ryanashcraft/FabBar), a recreation of
/// the iOS 26 Liquid Glass tab bar. Used on Android and iOS < 26 so the bar
/// matches the native iOS 26 `UITabBar`.
///
/// Ported behaviour:
/// - glass capsule 62 high, 2 px content padding, equal-width segments;
/// - resting indicator tinted with the label colour (8 % light, 15 % dark);
/// - the indicator jumps to the touched tab on touch down and follows the
///   finger; the selection is committed on touch up, cancel restores it;
/// - accent masking: icon and title are drawn in the accent colour only
///   inside the indicator capsule and in the inactive colour outside, so the
///   colour slides with the glass instead of switching instantly.
class GlassTabBar extends StatefulWidget {
  const GlassTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    this.longPressIndex,
    this.onLongPress,
    required this.isDark,
    required this.activeColor,
    required this.inactiveColor,
    required this.badgeColor,
  });

  final List<GlassTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  /// Tab that opens a menu on press-and-hold (no selection happens then).
  final int? longPressIndex;
  final VoidCallback? onLongPress;
  final bool isDark;
  final Color activeColor;
  final Color inactiveColor;
  final Color badgeColor;

  // FabBar `Constants`.
  static const height = 62.0;
  static const contentPadding = 2.0;

  /// FabBar adds 1 pt under the segments to optically centre the content.
  static const bottomInsetAdjustment = 1.0;
  static const iconAreaHeight = 26.0;

  /// Gap between the icon area and the title (measured on iOS 26).
  static const titleGap = 3.0;

  /// Matches the stroke weight of the iOS 26 tab bar glyphs.
  static const iconSize = 22.0;
  static const titleFontSize = 10.0;

  @override
  State<GlassTabBar> createState() => _GlassTabBarState();
}

class _GlassTabBarState extends State<GlassTabBar>
    with TickerProviderStateMixin {
  static const _settleSpring = SpringDescription(
    mass: 1,
    stiffness: 360,
    damping: 27,
  );

  /// iOS 26 pill is slightly wider than its segment.
  static const _indicatorWidthFactor = 1.12;

  /// Indicator position in segment units (0 = first tab).
  late final AnimationController _position = AnimationController.unbounded(
    vsync: this,
    value: widget.selectedIndex.toDouble(),
  );

  /// 0 = resting tinted pill, 1 = lifted clear glass lens (finger down).
  late final AnimationController _lift = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    reverseDuration: const Duration(milliseconds: 360),
  );

  int? _pointer;
  int _hoverIndex = 0;
  double _segmentWidth = 1;
  double _dragSpeed = 0;

  int get _count => widget.items.length;

  @override
  void didUpdateWidget(covariant GlassTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex && _pointer == null) {
      _settleTo(widget.selectedIndex);
    }
  }

  @override
  void dispose() {
    _cancelLongPress();
    _position.dispose();
    _lift.dispose();
    super.dispose();
  }

  void _settleTo(int index) {
    _position.animateWith(
      SpringSimulation(
        _settleSpring,
        _position.value,
        index.toDouble(),
        _position.velocity,
      ),
    );
  }

  int _indexAt(double dx) {
    final raw = (dx - GlassTabBar.contentPadding) / _segmentWidth;
    return raw.floor().clamp(0, _count - 1);
  }

  void _commit(int index) {
    if (index == widget.selectedIndex) return;
    widget.onSelect(index);
  }

  Timer? _longPressTimer;
  bool _longPressed = false;
  Offset _downPosition = Offset.zero;

  void _cancelLongPress() {
    _longPressTimer?.cancel();
    _longPressTimer = null;
  }

  void _onDown(PointerDownEvent event) {
    if (_pointer != null) return;
    _pointer = event.pointer;
    _dragSpeed = 0;
    final index = _indexAt(event.localPosition.dx);
    _hoverIndex = index;
    _longPressed = false;
    _downPosition = event.localPosition;
    _cancelLongPress();
    if (widget.onLongPress != null && index == widget.longPressIndex) {
      _longPressTimer = Timer(const Duration(milliseconds: 450), () {
        if (_pointer == null || !mounted) return;
        _longPressed = true;
        HapticFeedback.mediumImpact();
        _lift.reverse();
        _settleTo(widget.selectedIndex);
        widget.onLongPress?.call();
      });
    }
    // FabBar: move the indicator on touch down so the glass reacts to any tab.
    _settleTo(index);
    _lift.forward();
    if (index != widget.selectedIndex) HapticFeedback.selectionClick();
  }

  void _onMove(PointerMoveEvent event) {
    if (event.pointer != _pointer || _longPressed) return;
    if ((event.localPosition - _downPosition).distance > 12) {
      _cancelLongPress();
    }
    final slot =
        (event.localPosition.dx - GlassTabBar.contentPadding) / _segmentWidth -
        0.5;
    final target = slot.clamp(-0.2, _count - 0.8).toDouble();
    // Follow the finger 1:1. Restarting a spring on every move makes the
    // lens feel stuck instead of iOS-smooth.
    _dragSpeed = (target - _position.value).abs();
    _position.stop();
    _position.value = target;
    final hover = _indexAt(event.localPosition.dx);
    if (hover != _hoverIndex) {
      _hoverIndex = hover;
      HapticFeedback.selectionClick();
    }
  }

  void _onUp(PointerUpEvent event) {
    if (event.pointer != _pointer) return;
    _cancelLongPress();
    if (_longPressed) {
      _longPressed = false;
      _pointer = null;
      _dragSpeed = 0;
      _settleTo(widget.selectedIndex);
      return;
    }
    final index = _indexAt(event.localPosition.dx);
    _pointer = null;
    _dragSpeed = 0;
    _lift.reverse();
    _settleTo(index);
    _commit(index);
    // The parent may refuse the tab (e.g. profile while logged out opens the
    // login screen instead); slide back to whatever is really selected.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _pointer != null) return;
      if (widget.selectedIndex != index) _settleTo(widget.selectedIndex);
    });
  }

  void _onCancel(PointerCancelEvent event) {
    if (event.pointer != _pointer) return;
    _cancelLongPress();
    if (_longPressed) {
      _longPressed = false;
      _pointer = null;
      _dragSpeed = 0;
      _settleTo(widget.selectedIndex);
      return;
    }
    final index = _hoverIndex;
    _pointer = null;
    _dragSpeed = 0;
    _lift.reverse();
    _commit(index);
    _settleTo(index);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    // FabBar `segmentTintColor`: .label at 15 % (dark) / 8 % (light).
    final restingTint = isDark
        ? const Color.fromRGBO(255, 255, 255, 0.15)
        : const Color.fromRGBO(0, 0, 0, 0.08);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        const height = GlassTabBar.height;
        const pad = GlassTabBar.contentPadding;
        _segmentWidth = (width - pad * 2) / _count;

        // Built once per layout and cached in their own layers: the
        // animation below only moves clips and the indicator, it never
        // rebuilds or repaints the glass and the icons.
        final glass = RepaintBoundary(
          child: LiquidGlassSurface(
            isDark: isDark,
            size: Size(width, height),
            borderRadius: BorderRadius.circular(height / 2),
            child: const SizedBox.expand(),
          ),
        );
        final baseRow = RepaintBoundary(
          child: _TabRow(items: widget.items, color: widget.inactiveColor),
        );
        final accentRow = RepaintBoundary(
          child: _TabRow(items: widget.items, color: widget.activeColor),
        );
        final badgeRow = RepaintBoundary(
          child: _TabRow(
            items: widget.items,
            color: Colors.transparent,
            badgeColor: widget.badgeColor,
            badgesOnly: true,
          ),
        );

        return RawGestureDetector(
          behavior: HitTestBehavior.opaque,
          gestures: {
            EagerGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                  EagerGestureRecognizer.new,
                  (instance) {},
                ),
          },
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: _onDown,
            onPointerMove: _onMove,
            onPointerUp: _onUp,
            onPointerCancel: _onCancel,
            child: SizedBox(
              width: width,
              height: height,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(child: glass),
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: Listenable.merge([_position, _lift]),
                      builder: (context, _) {
                        final lift = Curves.easeOutCubic.transform(_lift.value);
                        final speed = _pointer != null
                            ? _dragSpeed * 18
                            : _position.isAnimating
                            ? _position.velocity.abs()
                            : 0.0;
                        final stretch = (speed * 0.03).clamp(0.0, 0.22);

                        // iOS 26: the selected pill is a bit wider than its
                        // segment but never leaves the bar.
                        final restWidth = _segmentWidth * _indicatorWidthFactor;
                        final center =
                            pad + (_position.value + 0.5) * _segmentWidth;
                        final restLeft = (center - restWidth / 2)
                            .clamp(pad, width - pad - restWidth)
                            .toDouble();
                        final rest = Rect.fromLTWH(
                          restLeft,
                          pad,
                          restWidth,
                          height - pad * 2,
                        );
                        final lens = Rect.fromCenter(
                          center: rest.center,
                          width: rest.width * (1 + lift * 0.14 + stretch),
                          height:
                              rest.height * (1 + lift * 0.28 - stretch * 0.25),
                        );
                        final lensShape = RRect.fromRectAndRadius(
                          lens,
                          Radius.circular(lens.height / 2),
                        );
                        final magnify = 1 + lift * 0.10;
                        final barCenter = Offset(width / 2, height / 2);

                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fromRect(
                              rect: lens,
                              child: CustomPaint(
                                painter: _IndicatorPainter(
                                  isDark: isDark,
                                  restingTint: restingTint,
                                  lift: lift,
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: ClipPath(
                                clipper: _LensClipper(lensShape, outside: true),
                                child: baseRow,
                              ),
                            ),
                            Positioned.fill(
                              child: ClipPath(
                                clipper: _LensClipper(
                                  lensShape,
                                  outside: false,
                                ),
                                child: Transform.scale(
                                  scale: magnify,
                                  origin: lens.center - barCenter,
                                  child: accentRow,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Positioned.fill(child: badgeRow),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Clips to the indicator capsule, or to everything but it.
class _LensClipper extends CustomClipper<Path> {
  const _LensClipper(this.lens, {required this.outside});

  final RRect lens;
  final bool outside;

  @override
  Path getClip(Size size) {
    final capsule = Path()..addRRect(lens);
    if (!outside) return capsule;
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(lens);
  }

  @override
  bool shouldReclip(covariant _LensClipper old) {
    return old.lens != lens || old.outside != outside;
  }
}

/// Selection indicator: the tinted resting pill fading into the lifted
/// clear glass lens. One painter with alpha (no `Opacity` layer).
class _IndicatorPainter extends CustomPainter {
  const _IndicatorPainter({
    required this.isDark,
    required this.restingTint,
    required this.lift,
  });

  final bool isDark;
  final Color restingTint;
  final double lift;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(size.height / 2),
    );

    if (lift < 1) {
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = restingTint.withValues(alpha: restingTint.a * (1 - lift)),
      );
    }
    if (lift <= 0.001) return;

    final a = lift;
    canvas.drawRRect(
      rrect.shift(const Offset(0, 3)),
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, (isDark ? 0.30 : 0.14) * a)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [
                  Color.fromRGBO(255, 255, 255, 0.16 * a),
                  Color.fromRGBO(255, 255, 255, 0.06 * a),
                  Color.fromRGBO(255, 255, 255, 0.10 * a),
                ]
              : [
                  Color.fromRGBO(255, 255, 255, 0.70 * a),
                  Color.fromRGBO(255, 255, 255, 0.38 * a),
                  Color.fromRGBO(255, 255, 255, 0.55 * a),
                ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(rect),
    );

    final sheen = Rect.fromLTWH(
      size.width * 0.14,
      size.height * 0.06,
      size.width * 0.72,
      size.height * 0.34,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(sheen, Radius.circular(sheen.height / 2)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.fromRGBO(255, 255, 255, (isDark ? 0.18 : 0.55) * a),
            const Color.fromRGBO(255, 255, 255, 0),
          ],
        ).createShader(sheen),
    );

    final hi = (isDark ? 0.60 : 0.95) * a;
    final lo = (isDark ? 0.10 : 0.20) * a;
    canvas.drawRRect(
      rrect.deflate(0.6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.fromRGBO(255, 255, 255, hi),
            Color.fromRGBO(255, 255, 255, lo),
            Color.fromRGBO(255, 255, 255, lo),
            Color.fromRGBO(255, 255, 255, hi * 0.8),
          ],
          stops: const [0.0, 0.35, 0.65, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _IndicatorPainter old) {
    return old.lift != lift ||
        old.isDark != isDark ||
        old.restingTint != restingTint;
  }
}

/// The segments laid out exactly like FabBar's segmented control. Drawn in
/// several layers (inactive, accent, badges) that must line up 1:1.
class _TabRow extends StatelessWidget {
  const _TabRow({
    required this.items,
    required this.color,
    this.badgeColor = Colors.transparent,
    this.badgesOnly = false,
  });

  final List<GlassTabItem> items;
  final Color color;
  final Color badgeColor;
  final bool badgesOnly;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          GlassTabBar.contentPadding,
          GlassTabBar.contentPadding,
          GlassTabBar.contentPadding,
          GlassTabBar.contentPadding + GlassTabBar.bottomInsetAdjustment,
        ),
        child: Row(
          children: [
            for (final item in items)
              Expanded(
                child: _TabContent(
                  item: item,
                  color: color,
                  badgeColor: badgeColor,
                  badgesOnly: badgesOnly,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// FabBar `TabItemContentView`: icon centred in a 28 pt area (nudged up 1),
/// 10 pt semibold title right below it.
class _TabContent extends StatelessWidget {
  const _TabContent({
    required this.item,
    required this.color,
    required this.badgeColor,
    required this.badgesOnly,
  });

  final GlassTabItem item;
  final Color color;
  final Color badgeColor;
  final bool badgesOnly;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    Widget icon = badgesOnly
        ? const SizedBox.square(dimension: GlassTabBar.iconSize)
        : _tabGlyph(item: item, color: color);

    if (badgesOnly && item.badge.isNotEmpty) {
      icon = Stack(
        clipBehavior: Clip.none,
        children: [
          icon,
          Positioned(
            left: GlassTabBar.iconSize - 8,
            top: -6,
            child: _Badge(label: item.badge, color: badgeColor),
          ),
        ],
      );
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: GlassTabBar.iconAreaHeight,
            child: Center(child: icon),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(2, GlassTabBar.titleGap, 2, 0),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                item.title,
                maxLines: 1,
                softWrap: false,
                textHeightBehavior: _textHeightBehavior,
                style: TextStyle(
                  fontSize: GlassTabBar.titleFontSize,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0,
                  height: 1.2,
                  color: badgesOnly ? Colors.transparent : color,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _tabGlyph({required GlassTabItem item, required Color color}) {
  final imageUrl = item.imageUrl?.trim() ?? '';
  if (imageUrl.isNotEmpty) {
    return ProfileAvatar(imageUrl: imageUrl, size: GlassTabBar.iconSize);
  }

  return SvgPicture.asset(
    item.iconAsset,
    width: GlassTabBar.iconSize,
    height: GlassTabBar.iconSize,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
  );
}

/// iOS `UITabBarItem` badge.
class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(9),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        maxLines: 1,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          height: 1,
          color: Colors.white,
        ),
      ),
    );
  }
}
