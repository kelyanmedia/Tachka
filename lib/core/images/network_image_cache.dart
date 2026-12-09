import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Decode/cache sizes for network images so low-RAM phones do not OOM,
/// while keeping files on disk so tabs and scroll do not re-download.
abstract final class NetworkImageCache {
  static const maxDevicePixelRatio = 2.0;
  static const _deviceChannel = MethodChannel('uz.carpro.app/device');

  static int maxCachedImages = 400;
  static int maxCachedBytes = 96 << 20;

  static Future<void> configure() async {
    CachedNetworkImageProvider.defaultCacheManager =
        AppImageCacheManager.instance;
    await _applyDeviceMemoryLimits();
    _applyImageCacheLimits();
  }

  static Future<void> _applyDeviceMemoryLimits() async {
    try {
      final raw = await _deviceChannel.invokeMapMethod<String, Object?>(
        'memoryInfo',
      );
      if (raw == null) return;

      final lowRam = raw['lowRam'] == true;
      final memoryClass = (raw['memoryClass'] as num?)?.toInt() ?? 256;
      final totalMem = (raw['totalMem'] as num?)?.toInt() ?? 0;
      final totalMb = totalMem > 0 ? totalMem ~/ (1024 * 1024) : memoryClass * 4;

      if (lowRam || memoryClass <= 128 || totalMb <= 2048) {
        maxCachedImages = 180;
        maxCachedBytes = 48 << 20;
      } else if (memoryClass <= 192 || totalMb <= 3072) {
        maxCachedImages = 280;
        maxCachedBytes = 72 << 20;
      }
    } catch (_) {
      maxCachedImages = 60;
      maxCachedBytes = 24 << 20;
    }
  }

  static void _applyImageCacheLimits() {
    final cache = PaintingBinding.instance.imageCache;
    cache.maximumSize = maxCachedImages;
    cache.maximumSizeBytes = maxCachedBytes;
  }

  static int pixels(
    BuildContext context,
    double logicalPx, {
    int cap = 720,
  }) {
    final safeLogical = logicalPx.isFinite && logicalPx > 0 ? logicalPx : 360;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final safeDpr =
        dpr.isFinite ? dpr.clamp(1.0, maxDevicePixelRatio) : 2.0;
    return (safeLogical * safeDpr).round().clamp(1, cap);
  }
}

/// Disk cache that keeps images for 30 days even when the CDN sends
/// `Cache-Control: no-cache`.
class AppImageCacheManager extends CacheManager with ImageCacheManager {
  AppImageCacheManager._()
      : super(
          Config(
            _key,
            stalePeriod: _ttl,
            maxNrOfCacheObjects: 800,
            fileService: _PersistentHttpFileService(),
          ),
        );

  static const _key = 'carproImageCache';
  static const _ttl = Duration(days: 30);
  static final AppImageCacheManager instance = AppImageCacheManager._();
}

class _PersistentHttpFileService extends HttpFileService {
  @override
  Future<FileServiceResponse> get(
    String url, {
    Map<String, String>? headers,
  }) async {
    final response = await super.get(url, headers: headers);
    return _FixedTtlResponse(response);
  }
}

class _FixedTtlResponse implements FileServiceResponse {
  _FixedTtlResponse(this._inner);

  final FileServiceResponse _inner;

  @override
  Stream<List<int>> get content => _inner.content;

  @override
  int? get contentLength => _inner.contentLength;

  @override
  int get statusCode => _inner.statusCode;

  @override
  DateTime get validTill => DateTime.now().add(AppImageCacheManager._ttl);

  @override
  String? get eTag => _inner.eTag;

  @override
  String get fileExtension => _inner.fileExtension;
}

