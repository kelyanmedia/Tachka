import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_colors.dart';
import '../theme/auth_theme.dart';

/// Figma like icon — 19×16, 1.5px outline, optional 25×24 frame for circle widget.
class LikeIcon extends StatelessWidget {
  const LikeIcon({
    super.key,
    required this.isLiked,
    this.color,
    this.useFigmaFrame = true,
    this.size,
  });

  final bool isLiked;
  final Color? color;

  /// Positions the icon at left 3 / top 4 inside the circle widget padded area.
  final bool useFigmaFrame;

  /// Optional width; height keeps the 19×16 Figma aspect ratio.
  final double? size;

  double get _iconWidth => size ?? AuthTheme.likeIconWidth;

  double get _iconHeight =>
      size != null
          ? size! * AuthTheme.likeIconHeight / AuthTheme.likeIconWidth
          : AuthTheme.likeIconHeight;

  Widget _heart(Color tint) {
    if (isLiked) {
      return SvgPicture.asset(
        ResIcons.liked,
        width: _iconWidth,
        height: _iconHeight,
        fit: BoxFit.contain,
      );
    }

    return SvgPicture.asset(
      ResIcons.favoritesOutline,
      width: _iconWidth,
      height: _iconHeight,
      fit: BoxFit.contain,
      colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Figma Common: base icon color is white in dark mode.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tint = color ??
        IconTheme.of(context).color ??
        (isDark ? AppColors.white : AuthTheme.likeIconColor);
    final heart = _heart(tint);

    if (!useFigmaFrame) {
      return SizedBox(
        width: _iconWidth,
        height: _iconHeight,
        child: heart,
      );
    }

    return Align(
      alignment: Alignment.center,
      child: SizedBox(
        width: AuthTheme.likeIconFrameWidth,
        height: AuthTheme.likeIconFrameHeight,
        child: Padding(
          padding: AuthTheme.likeIconInset,
          child: heart,
        ),
      ),
    );
  }
}
