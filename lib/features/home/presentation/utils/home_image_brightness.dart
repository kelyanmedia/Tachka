import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../../../../core/images/network_image_cache.dart';

abstract final class HomeImageBrightness {
  static final _cache = <String, bool>{};
  static final _cornerCache = <String, bool?>{};
  static final _cornerPending = <String, Future<bool?>>{};

  /// Result of [isTopRightDark] if it was already computed (no flicker when a
  /// card scrolls back into view). `null` → unknown or transparent corner.
  static bool? cachedTopRight(String path) => _cornerCache[path];

  static bool hasTopRight(String path) => _cornerCache.containsKey(path);

  /// Whether the top-right corner of the photo — where the favorite heart
  /// sits on product cards — is dark. `null` when the corner is transparent
  /// (the card background shows through) or the image could not be read.
  static Future<bool?> isTopRightDark(String path) {
    if (_cornerCache.containsKey(path)) {
      return Future.value(_cornerCache[path]);
    }
    return _cornerPending[path] ??= _computeTopRight(path).then((value) {
      _cornerCache[path] = value;
      _cornerPending.remove(path);
      return value;
    });
  }

  static Future<bool?> _computeTopRight(String path) async {
    try {
      final Uint8List bytes;
      if (path.startsWith('http://') || path.startsWith('https://')) {
        // Same cache as the card image — no second download.
        final file = await AppImageCacheManager.instance.getSingleFile(path);
        bytes = await file.readAsBytes();
      } else {
        final data = await rootBundle.load(path);
        bytes = data.buffer.asUint8List();
      }
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: 40);
      final frame = await codec.getNextFrame();
      final image = frame.image;
      final byteData =
          await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      final width = image.width;
      final height = image.height;
      image.dispose();
      if (byteData == null || width == 0 || height == 0) return null;

      final pixels = byteData.buffer.asUint8List();
      var luminance = 0.0;
      var opaque = 0;
      var total = 0;
      for (var y = 0; y < (height * 0.4).ceil(); y++) {
        for (var x = (width * 0.55).floor(); x < width; x++) {
          total++;
          final offset = (y * width + x) * 4;
          if (pixels[offset + 3] < 128) continue;
          luminance += 0.299 * pixels[offset] +
              0.587 * pixels[offset + 1] +
              0.114 * pixels[offset + 2];
          opaque++;
        }
      }
      if (total == 0 || opaque < total * 0.5) return null;
      return luminance / opaque < 140;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> isDark(String path) async {
    final cached = _cache[path];
    if (cached != null) return cached;

    try {
      final Uint8List bytes;
      if (path.startsWith('http://') || path.startsWith('https://')) {
        final file = await AppImageCacheManager.instance.getSingleFile(path);
        bytes = await file.readAsBytes();
      } else {
        final data = await rootBundle.load(path);
        bytes = data.buffer.asUint8List();
      }

      final isDark = await _isDarkBytes(bytes);
      _cache[path] = isDark;
      return isDark;
    } catch (_) {
      _cache[path] = false;
      return false;
    }
  }

  static Future<bool> _isDarkBytes(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: 48,
    );
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final width = image.width;
    final height = image.height;
    image.dispose();

    if (byteData == null || width == 0 || height == 0) {
      return false;
    }

    final pixels = byteData.buffer.asUint8List();
    var totalLuminance = 0.0;
    var sampleCount = 0;

    for (var y = 0; y < height; y += 2) {
      for (var x = 0; x < width; x += 2) {
        final offset = (y * width + x) * 4;
        final a = pixels[offset + 3];
        if (a < 16) continue;
        final r = pixels[offset];
        final g = pixels[offset + 1];
        final b = pixels[offset + 2];
        totalLuminance += 0.299 * r + 0.587 * g + 0.114 * b;
        sampleCount++;
      }
    }

    if (sampleCount == 0) return false;
    return (totalLuminance / sampleCount) < 128;
  }
}
