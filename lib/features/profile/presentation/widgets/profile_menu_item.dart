import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/section_arrow_icon.dart';
import '../../../../core/widgets/tap_area.dart';

class ProfileMenuItem extends StatelessWidget {
  const ProfileMenuItem({
    super.key,
    this.iconPath,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.icon,
  });

  final String? iconPath;
  final IconData? icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  static const iconSize = 24.0;
  static const arrowSize = 24.0;
  static const leadingIconColor = AppColors.grey700;
  static const trailingArrowColor = AppColors.grey700;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = palette.title;
    final subtitleColor = isDark ? palette.body : AppColors.grey500;
    final leadingColor = isDark ? AppColors.white : leadingIconColor;
    final arrowColor = isDark ? AppColors.white : trailingArrowColor;

    return TapArea(
      onTap: onTap,
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: iconSize,
                height: iconSize,
                child: Center(
                  child: _LeadingIcon(
                    icon: icon,
                    iconPath: iconPath,
                    color: leadingColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: _textHeightBehavior,
                      style: AppTextStyles.h6.copyWith(
                        height: 1,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: _textHeightBehavior,
                      style: AppTextStyles.caption.copyWith(
                        height: 1,
                        color: subtitleColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: arrowSize,
                height: arrowSize,
                child: Center(
                  child: SectionArrowIcon(
                    size: arrowSize,
                    color: arrowColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LeadingIcon extends StatelessWidget {
  const _LeadingIcon({
    required this.icon,
    required this.iconPath,
    required this.color,
  });

  final IconData? icon;
  final String? iconPath;
  final Color color;

  @override
  Widget build(BuildContext context) {
    const size = ProfileMenuItem.iconSize;

    if (icon != null) {
      return Icon(icon, size: size, color: color);
    }

    final asset = iconPath!;
    if (asset.endsWith('.svg')) {
      return SvgPicture.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.contain,
        alignment: Alignment.center,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      );
    }

    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheSize = (size * dpr).round().clamp(size.round(), 128);
    return Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      isAntiAlias: true,
      cacheWidth: cacheSize,
      cacheHeight: cacheSize,
      gaplessPlayback: true,
      color: color,
      colorBlendMode: BlendMode.srcIn,
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          Icons.image_not_supported_outlined,
          size: size,
          color: color,
        );
      },
    );
  }
}
