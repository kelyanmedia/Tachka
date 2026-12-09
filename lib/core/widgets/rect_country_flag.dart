import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../app/theme/app_palette.dart';
import '../../core/images/network_image_cache.dart';

/// Figma language row flag — 29×20, 4px radius, rectangular (not circle).
class RectCountryFlag extends StatelessWidget {
  const RectCountryFlag({
    super.key,
    required this.isoCode,
    this.width = 29,
    this.height = 20,
    this.radius = 4,
  });

  final String isoCode;
  final double width;
  final double height;
  final double radius;

  String get _imageUrl {
    final code = isoCode.trim().toLowerCase();
    return 'https://flagcdn.com/w80/$code.png';
  }

  @override
  Widget build(BuildContext context) {
    final cacheWidth = NetworkImageCache.pixels(context, width);
    final placeholderColor = context.palette.surfaceMuted;

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: width,
        height: height,
        child: CachedNetworkImage(
          imageUrl: _imageUrl,
          width: width,
          height: height,
          fit: BoxFit.cover,
          memCacheWidth: cacheWidth,
          maxWidthDiskCache: cacheWidth,
          fadeInDuration: Duration.zero,
          fadeOutDuration: Duration.zero,
          placeholder: (_, _) => ColoredBox(
            color: placeholderColor,
            child: SizedBox(width: width, height: height),
          ),
          errorWidget: (_, _, _) => ColoredBox(
            color: placeholderColor,
            child: SizedBox(width: width, height: height),
          ),
        ),
      ),
    );
  }
}
