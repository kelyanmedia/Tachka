import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../core/images/network_image_cache.dart';
import '../../data/models/blog_post.dart';

class BlogPostImage extends StatelessWidget {
  const BlogPostImage({
    super.key,
    required this.post,
    required this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final BlogPost post;
  final double height;
  final double? width;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final image = _buildImage(context);

    if (borderRadius == null) {
      return image;
    }

    return ClipRRect(
      borderRadius: borderRadius!,
      child: image,
    );
  }

  Widget _buildImage(BuildContext context) {
    if (post.hasNetworkImage) {
      final cacheLogicalWidth = width != null && width!.isFinite && width! > 0
          ? width!
          : MediaQuery.sizeOf(context).width;
      final cacheWidth = NetworkImageCache.pixels(context, cacheLogicalWidth);

      return CachedNetworkImage(
        key: ValueKey<String>(post.imageUrl),
        imageUrl: post.imageUrl,
        height: height,
        width: width,
        fit: fit,
        memCacheWidth: cacheWidth,
        maxWidthDiskCache: cacheWidth,
        fadeInDuration: Duration.zero,
        fadeOutDuration: Duration.zero,
        placeholder: (_, _) => _placeholder(),
        errorWidget: (_, _, _) => _placeholder(),
      );
    }

    if (post.image.isNotEmpty) {
      return Image.asset(
        post.image,
        height: height,
        width: width,
        fit: fit,
        errorBuilder: (_, _, _) => _fallbackAsset(),
      );
    }

    return _fallbackAsset();
  }

  Widget _placeholder() {
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final color = isDark
            ? context.palette.surface
            : const Color(0xFFEDEDED);
        return ColoredBox(
          color: color,
          child: SizedBox(height: height, width: width),
        );
      },
    );
  }

  Widget _fallbackAsset() {
    return _placeholder();
  }
}
