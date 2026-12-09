import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../core/images/network_image_cache.dart';
import '../../../../core/config/app_config.dart';

/// Circular profile avatar with default icon when no image is available.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    this.imageUrl,
    this.localPath,
    this.size = 72,
    this.isLoading = false,
  });

  final String? imageUrl;
  final String? localPath;
  final double size;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(
        child: ColoredBox(
          color: palette.surfaceMuted,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _image(context, palette),
              if (isLoading)
                ColoredBox(
                  color: Colors.black.withValues(alpha: 0.35),
                  child: const Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _image(BuildContext context, AppPalette palette) {
    final local = localPath?.trim() ?? '';
    if (local.isNotEmpty && File(local).existsSync()) {
      return Image.file(
        File(local),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _defaultIcon(palette),
      );
    }

    final remoteOrLocal = imageUrl?.trim() ?? '';
    if (remoteOrLocal.isNotEmpty &&
        !remoteOrLocal.startsWith('http://') &&
        !remoteOrLocal.startsWith('https://') &&
        File(remoteOrLocal).existsSync()) {
      return Image.file(
        File(remoteOrLocal),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _defaultIcon(palette),
      );
    }

    final resolved = AppConfig.resolveMediaUrl(imageUrl);
    if (resolved.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: resolved,
        width: size,
        height: size,
        fit: BoxFit.cover,
        memCacheWidth: NetworkImageCache.pixels(context, size),
        maxWidthDiskCache: NetworkImageCache.pixels(context, size),
        fadeInDuration: Duration.zero,
        fadeOutDuration: Duration.zero,
        placeholder: (_, _) => _defaultIcon(palette),
        errorWidget: (_, _, _) => _defaultIcon(palette),
      );
    }

    return _defaultIcon(palette);
  }

  Widget _defaultIcon(AppPalette palette) {
    return Center(
      child: SvgPicture.asset(
        ResIcons.profileOutline,
        width: size * 0.45,
        height: size * 0.45,
        colorFilter: ColorFilter.mode(
          palette.muted,
          BlendMode.srcIn,
        ),
      ),
    );
  }
}
