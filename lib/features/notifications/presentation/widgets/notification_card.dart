import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/images/network_image_cache.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../models/app_notification.dart';

class NotificationCard extends StatelessWidget {
  const NotificationCard({
    super.key,
    required this.notification,
    this.onTap,
  });

  final AppNotification notification;
  final VoidCallback? onTap;

  static const cardRadius = 24.0;
  static const cardPadding = 16.0;
  static const imageSize = 104.0;
  static const imageRadius = 14.0;
  static const imageGap = 16.0;
  static const iconPadding = 14.0;
  static const titleToDescriptionGap = 6.0;
  static const descriptionToDateGap = 10.0;
  static const calendarIconSize = 18.0;
  static const calendarGap = 4.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  String get _title {
    final direct = notification.title?.trim();
    if (direct != null && direct.isNotEmpty) {
      return direct;
    }

    final key = notification.titleKey?.trim();
    if (key != null && key.isNotEmpty) {
      return key.tr();
    }

    return '';
  }

  String get _description {
    final direct = notification.description?.trim();
    if (direct != null && direct.isNotEmpty) {
      return direct;
    }

    final key = notification.descriptionKey?.trim();
    if (key != null && key.isNotEmpty) {
      return key.tr();
    }

    return '';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TapArea(
      onTap: onTap,
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(cardRadius),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(
          color: isDark ? palette.chipBackground : AppColors.white,
          borderRadius: BorderRadius.circular(cardRadius),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageContainer(context, isDark, palette),
            const SizedBox(width: imageGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: _textHeightBehavior,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                      letterSpacing: 18 * -0.02,
                      color: palette.title,
                    ),
                  ),
                  if (_description.isNotEmpty) ...[
                    const SizedBox(height: titleToDescriptionGap),
                    Text(
                      _description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: _textHeightBehavior,
                      style: AppTextStyles.body2.copyWith(
                        color: isDark ? palette.body : AppColors.grey500,
                      ),
                    ),
                  ],
                  if (notification.date.isNotEmpty) ...[
                    const SizedBox(height: descriptionToDateGap),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(
                          ResIcons.calendar,
                          width: calendarIconSize,
                          height: calendarIconSize,
                          colorFilter: ColorFilter.mode(
                            isDark ? palette.accent : AppColors.brand100,
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(width: calendarGap),
                        Text(
                          notification.date,
                          textHeightBehavior: _textHeightBehavior,
                          style: AppTextStyles.caption.copyWith(
                            color: isDark ? palette.accent : AppColors.brand100,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageContainer(
    BuildContext context,
    bool isDark,
    AppPalette palette,
  ) {
    return Container(
      width: imageSize,
      height: imageSize,
      decoration: BoxDecoration(
        color: isDark ? palette.surface : AppColors.grey100,
        borderRadius: BorderRadius.circular(imageRadius),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: _buildIcon(context),
    );
  }

  Widget _buildIcon(BuildContext context) {
    if (notification.type == NotificationType.promotion) {
      return Padding(
        padding: const EdgeInsets.all(iconPadding),
        child: SvgPicture.asset(
          ResIcons.discount,
          fit: BoxFit.contain,
        ),
      );
    }

    final imagePath = notification.imagePath;
    if (imagePath != null && notification.isNetworkImage) {
      return CachedNetworkImage(
        imageUrl: imagePath,
        width: imageSize,
        height: imageSize,
        fit: BoxFit.cover,
        memCacheWidth: NetworkImageCache.pixels(context, imageSize),
        maxWidthDiskCache: NetworkImageCache.pixels(context, imageSize),
        placeholder: (_, __) => Image.asset(
          ResImages.product1,
          width: imageSize,
          height: imageSize,
          fit: BoxFit.cover,
        ),
        errorWidget: (_, __, ___) => Image.asset(
          ResImages.product1,
          width: imageSize,
          height: imageSize,
          fit: BoxFit.cover,
        ),
      );
    }

    return Image.asset(
      imagePath ?? ResImages.product1,
      width: imageSize,
      height: imageSize,
      fit: BoxFit.cover,
    );
  }
}
