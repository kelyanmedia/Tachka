import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../config/app_config.dart';
import '../images/network_image_cache.dart';

/// Native iOS 26 Liquid Glass (UIGlassEffect / UISegmentedControl).
///
/// Views are registered in `ios/Runner/NativeGlassViews.swift`.
abstract final class NativeGlass {
  static final bool isSupported = _detect();

  static bool _detect() {
    if (kIsWeb || !Platform.isIOS) return false;
    final match = RegExp(r'(\d+)').firstMatch(Platform.operatingSystemVersion);
    final major = int.tryParse(match?.group(1) ?? '') ?? 0;
    return major >= 26;
  }

  static int argb(Color color) => color.toARGB32();
}

/// One tab of [NativeGlassTabBar].
class NativeTabItem {
  const NativeTabItem({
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

/// System iOS 26 `UITabBar` (floating Liquid Glass capsule with the
/// draggable selection lens). Only use when [NativeGlass.isSupported].
class NativeGlassTabBar extends StatefulWidget {
  const NativeGlassTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    required this.isDark,
    required this.selectedColor,
    required this.unselectedColor,
    required this.badgeColor,
    this.longPressIndex,
    this.onLongPress,
  });

  final List<NativeTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  /// Tab that opens a menu on press-and-hold (it is not selected then).
  final int? longPressIndex;
  final VoidCallback? onLongPress;
  final bool isDark;
  final Color selectedColor;
  final Color unselectedColor;
  final Color badgeColor;

  @override
  State<NativeGlassTabBar> createState() => _NativeGlassTabBarState();
}

class _NativeGlassTabBarState extends State<NativeGlassTabBar> {
  static const _iconPoints = 24.0;
  static const _iconScale = 3.0;
  static final Map<String, Uint8List> _iconCache = {};

  MethodChannel? _channel;
  List<Uint8List>? _icons;
  List<bool> _originalIcons = const [];

  @override
  void initState() {
    super.initState();
    _loadIcons();
  }

  Future<void> _loadIcons({bool notifyNative = false}) async {
    final icons = <Uint8List>[];
    final originals = <bool>[];
    for (final item in widget.items) {
      final url = item.imageUrl?.trim() ?? '';
      if (url.isNotEmpty) {
        final rendered = await _renderAvatar(url);
        if (rendered != null) {
          icons.add(rendered);
          originals.add(true);
          continue;
        }
      }
      icons.add(
        _iconCache[item.iconAsset] ??= await _renderSvg(item.iconAsset),
      );
      originals.add(false);
    }
    if (!mounted) return;
    final isFirst = _icons == null;
    _icons = icons;
    _originalIcons = originals;
    if (isFirst) {
      setState(() {});
    } else if (notifyNative) {
      _pushNativeUpdate(includeIcons: true);
    }
  }

  static Future<Uint8List> _renderSvg(String asset) async {
    final info = await vg.loadPicture(SvgAssetLoader(asset), null);
    const px = _iconPoints * _iconScale;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final w = info.size.width <= 0 ? px : info.size.width;
    final h = info.size.height <= 0 ? px : info.size.height;
    final scale = px / (w > h ? w : h);
    canvas.translate((px - w * scale) / 2, (px - h * scale) / 2);
    canvas.scale(scale);
    canvas.drawPicture(info.picture);
    final image = await recorder.endRecording().toImage(px.toInt(), px.toInt());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    info.picture.dispose();
    image.dispose();
    return bytes!.buffer.asUint8List();
  }

  static Future<Uint8List?> _renderAvatar(String rawUrl) async {
    final cacheKey = rawUrl;
    final cached = _iconCache[cacheKey];
    if (cached != null) return cached;

    try {
      final bytes = await _avatarBytes(rawUrl);
      if (bytes == null || bytes.isEmpty) return null;
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final circular = await _circularPng(frame.image);
      frame.image.dispose();
      if (circular != null) _iconCache[cacheKey] = circular;
      return circular;
    } catch (_) {
      return null;
    }
  }

  static Future<Uint8List?> _avatarBytes(String rawUrl) async {
    if (!rawUrl.startsWith('http://') && !rawUrl.startsWith('https://')) {
      final file = File(rawUrl);
      if (await file.exists()) return file.readAsBytes();
    }
    final resolved = AppConfig.resolveMediaUrl(rawUrl);
    if (resolved.isEmpty) return null;
    final file = await AppImageCacheManager.instance.getSingleFile(resolved);
    return file.readAsBytes();
  }

  static Future<Uint8List?> _circularPng(ui.Image image) async {
    final px = (_iconPoints * _iconScale).round();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final dest = Rect.fromLTWH(0, 0, px.toDouble(), px.toDouble());
    canvas.clipPath(Path()..addOval(dest));
    final srcW = image.width.toDouble();
    final srcH = image.height.toDouble();
    if (srcW <= 0 || srcH <= 0) return null;
    final scale = math.max(px / srcW, px / srcH);
    final w = srcW * scale;
    final h = srcH * scale;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, srcW, srcH),
      Rect.fromLTWH((px - w) / 2, (px - h) / 2, w, h),
      Paint()
        ..isAntiAlias = true
        ..filterQuality = FilterQuality.medium,
    );
    final out = await recorder.endRecording().toImage(px, px);
    final bytes = await out.toByteData(format: ui.ImageByteFormat.png);
    out.dispose();
    return bytes?.buffer.asUint8List();
  }

  Map<String, Object?> _state({bool includeIcons = false}) {
    final icons = _icons;
    return {
      'selectedIndex': widget.selectedIndex,
      'isDark': widget.isDark,
      'titles': [for (final item in widget.items) item.title],
      'badges': [for (final item in widget.items) item.badge],
      'selectedColor': NativeGlass.argb(widget.selectedColor),
      'unselectedColor': NativeGlass.argb(widget.unselectedColor),
      'badgeColor': NativeGlass.argb(widget.badgeColor),
      'longPressIndex': widget.onLongPress == null
          ? -1
          : (widget.longPressIndex ?? -1),
      if (includeIcons && icons != null) ...{
        'icons': icons,
        'originalIcons': _originalIcons,
      },
    };
  }

  void _pushNativeUpdate({bool includeIcons = false}) {
    _channel?.invokeMethod<void>('update', _state(includeIcons: includeIcons));
  }

  @override
  void didUpdateWidget(covariant NativeGlassTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final urlsChanged = !listEquals(
      [for (final item in oldWidget.items) item.imageUrl],
      [for (final item in widget.items) item.imageUrl],
    );
    if (urlsChanged) {
      _loadIcons(notifyNative: true);
      return;
    }
    _pushNativeUpdate();
  }

  /// Native bar already moved its lens; snap back if Flutter rejects
  /// the tap (e.g. profile tab while logged out opens login instead).
  void resync() => _channel?.invokeMethod<void>('update', _state());

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icons = _icons;
    if (icons == null) return const SizedBox.expand();

    return UiKitView(
      viewType: 'carpro/glass_tabbar',
      creationParams: {
        ..._state(),
        'items': [
          for (var i = 0; i < widget.items.length; i++)
            {
              'title': widget.items[i].title,
              'icon': icons[i],
              'original': i < _originalIcons.length && _originalIcons[i],
            },
        ],
      },
      creationParamsCodec: const StandardMessageCodec(),
      gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
        Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
      },
      onPlatformViewCreated: (id) {
        final channel = MethodChannel('carpro/glass_tabbar_$id');
        channel.setMethodCallHandler((call) async {
          if (call.method == 'longPress') {
            widget.onLongPress?.call();
            return;
          }
          if (call.method == 'select' && call.arguments is int) {
            widget.onSelect(call.arguments as int);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) resync();
            });
          }
        });
        _channel = channel;
      },
    );
  }
}

/// Telegram-style two (or more) option switch.
///
/// iOS 26: system `UISegmentedControl` with Liquid Glass.
/// Elsewhere: Flutter capsule track with a sliding glass pill.
class GlassSegmentedControl extends StatefulWidget {
  const GlassSegmentedControl({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    this.height = 44,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final double height;

  @override
  State<GlassSegmentedControl> createState() => _GlassSegmentedControlState();
}

class _GlassSegmentedControlState extends State<GlassSegmentedControl> {
  MethodChannel? _channel;

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Map<String, Object?> _params() {
    final isDark = _isDark;
    return {
      'labels': widget.labels,
      'selectedIndex': widget.selectedIndex,
      'isDark': isDark,
      'fontSize': 15.0,
      'textColor': NativeGlass.argb(isDark ? Colors.white : Colors.black),
      'selectedTextColor': NativeGlass.argb(
        isDark ? Colors.white : Colors.black,
      ),
    };
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _channel?.invokeMethod<void>('update', _params());
  }

  @override
  void didUpdateWidget(covariant GlassSegmentedControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex ||
        !listEquals(oldWidget.labels, widget.labels)) {
      _channel?.invokeMethod<void>('update', _params());
    }
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!NativeGlass.isSupported) {
      return _FlutterGlassSegmented(
        labels: widget.labels,
        selectedIndex: widget.selectedIndex,
        onChanged: widget.onChanged,
        height: widget.height,
      );
    }

    return SizedBox(
      height: widget.height,
      child: UiKitView(
        viewType: 'carpro/glass_segmented',
        creationParams: _params(),
        creationParamsCodec: const StandardMessageCodec(),
        gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
          Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
        },
        onPlatformViewCreated: (id) {
          final channel = MethodChannel('carpro/glass_segmented_$id');
          channel.setMethodCallHandler((call) async {
            if (call.method == 'valueChanged' && call.arguments is int) {
              widget.onChanged(call.arguments as int);
            }
          });
          _channel = channel;
        },
      ),
    );
  }
}

class _FlutterGlassSegmented extends StatelessWidget {
  const _FlutterGlassSegmented({
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    required this.height,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final double height;

  static const _inset = 3.0;
  static const _duration = Duration(milliseconds: 320);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final count = labels.length;
    final trackColor = isDark
        ? const Color.fromRGBO(255, 255, 255, 0.08)
        : const Color.fromRGBO(118, 118, 128, 0.12);
    final pillColor = isDark
        ? const Color.fromRGBO(255, 255, 255, 0.14)
        : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    final alignX = count <= 1 ? 0.0 : -1 + 2 * selectedIndex / (count - 1);

    return Container(
      height: height,
      padding: const EdgeInsets.all(_inset),
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: _duration,
            curve: Curves.easeOutBack,
            alignment: Alignment(alignX, 0),
            child: FractionallySizedBox(
              widthFactor: 1 / count,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: pillColor,
                  borderRadius: BorderRadius.circular(height / 2),
                  border: Border.all(
                    color: Color.fromRGBO(255, 255, 255, isDark ? 0.28 : 0.9),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color.fromRGBO(0, 0, 0, isDark ? 0.35 : 0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < count; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (i == selectedIndex) return;
                      HapticFeedback.selectionClick();
                      onChanged(i);
                    },
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: _duration,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: i == selectedIndex
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: textColor.withValues(
                            alpha: i == selectedIndex ? 1 : 0.7,
                          ),
                        ),
                        child: Text(
                          labels[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
