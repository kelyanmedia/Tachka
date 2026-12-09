import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/images/network_image_cache.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../home/presentation/models/home_models.dart';

class CategoryImage extends StatelessWidget {
  const CategoryImage({
    super.key,
    required this.category,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.applyDarkTint = false,
  });

  final HomeCategoryItem category;
  final double? width;
  final double? height;
  final BoxFit fit;
  final bool applyDarkTint;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tintColor = applyDarkTint && isDark ? palette.categoryCardContent : null;

    final image = _buildImage(context, palette);

    if (tintColor != null && !_usesNetworkImage && category.isSvg) {
      return ColorFiltered(
        colorFilter: ColorFilter.mode(tintColor, BlendMode.srcIn),
        child: image,
      );
    }

    return image;
  }

  bool get _usesNetworkImage {
    final path = category.imagePath;
    return path.isNotEmpty &&
        (category.isNetworkImage ||
            path.startsWith('http://') ||
            path.startsWith('https://'));
  }

  Widget _buildImage(BuildContext context, AppPalette palette) {
    if (_usesNetworkImage) {
      final cacheWidth = NetworkImageCache.pixels(
        context,
        width ?? 180,
        cap: 480,
      );
      return CachedNetworkImage(
        imageUrl: category.imagePath,
        width: width,
        height: height,
        fit: fit,
        memCacheWidth: cacheWidth,
        maxWidthDiskCache: cacheWidth,
        placeholder: (_, _) => _emptyImage(),
        errorWidget: (_, _, _) => _emptyImage(),
      );
    }

    final path = category.imagePath.trim();
    if (path.isEmpty) {
      return _emptyImage();
    }

    if (category.isSvg) {
      return SvgPicture.asset(
        path,
        width: width,
        height: height,
        fit: fit,
      );
    }

    return Image.asset(
      path,
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.high,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => _emptyImage(),
    );
  }

  Widget _emptyImage() {
    if (width == null && height == null) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: width,
      height: height,
    );
  }
}
