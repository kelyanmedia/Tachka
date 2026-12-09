import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../../../../core/images/network_image_cache.dart';

abstract final class HomeImageBrightness {
  static final _cache = <String, bool>{};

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
