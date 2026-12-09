import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../promotions/data/models/app_promotion.dart';
import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/images/network_image_cache.dart';
import '../../../../app/router/route_names.dart';
import '../../../../core/navigation/website_catalog_link.dart';
import '../theme/home_layout.dart';
import 'home_pill_button.dart';

class HomePromoBanner extends StatelessWidget {
  const HomePromoBanner({
    super.key,
    required this.promotion,
  });

  final AppPromotion promotion;

  static const designWidth = 392.0;
  static const height = 168.0;
  static const borderRadius = 30.0;
  static const horizontalPadding = 20.0;
  static const bottomPadding = 20.0;
  static const buttonWidth = 172.0;
  static const buttonHeight = 40.0;
  static const buttonRadius = 16.0;
  static const buttonPadding = EdgeInsets.fromLTRB(12, 4, 12, 4);
  static const buttonContentGap = 8.0;
  static const buttonArrowSize = 20.0;
  static const buttonBackgroundColor = Color(0x1A000000);

  static const overlayGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0x00000000),
      Color(0xC2000000),
    ],
  );

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  double _contentWidth(BuildContext context) {
    final availableWidth =
        MediaQuery.sizeOf(context).width - HomeLayout.screenHorizontalPadding * 2;
    return availableWidth.clamp(0, designWidth).toDouble();
  }

  void _openCta(BuildContext context) {
    final url = promotion.ctaUrl.trim();
    final brandSlug = WebsiteCatalogLink.brandId(url);
    if (brandSlug != null) {
      context.push(RouteNames.brandPath(brandSlug), extra: promotion.title);
      return;
    }

    final route = WebsiteCatalogLink.inAppRoute(url);
    if (route != null) {
      context.push(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = promotion.title.isNotEmpty
        ? promotion.title
        : 'home.promo_title'.tr();

    return Align(
      alignment: Alignment.centerLeft,
      child: SizedBox(
        width: _contentWidth(context),
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(borderRadius),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (promotion.imageUrl.isNotEmpty)
                    CachedNetworkImage(
                      imageUrl: promotion.imageUrl,
                      fit: BoxFit.cover,
                      memCacheWidth: NetworkImageCache.pixels(
                        context,
                        _contentWidth(context),
                        cap: 720,
                      ),
                      maxWidthDiskCache: NetworkImageCache.pixels(
                        context,
                        _contentWidth(context),
                        cap: 720,
                      ),
                      placeholder: (context, url) => Image.asset(
                        ResImages.promoAksiya,
                        fit: BoxFit.cover,
                      ),
                      errorWidget: (context, url, error) => Image.asset(
                        ResImages.promoAksiya,
                        fit: BoxFit.cover,
                      ),
                    )
                  else
                    Image.asset(
                      ResImages.promoAksiya,
                      fit: BoxFit.cover,
                    ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: overlayGradient,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: horizontalPadding,
              right: horizontalPadding,
              top: bottomPadding,
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textHeightBehavior: _textHeightBehavior,
                style: AppTextStyles.h4.copyWith(color: AppColors.white),
              ),
            ),
            Positioned(
              left: horizontalPadding,
              bottom: bottomPadding,
              child: HomePillButton(
                label: 'home.more_details'.tr(),
                width: buttonWidth,
                height: buttonHeight,
                borderRadius: buttonRadius,
                fontSize: 16,
                arrowSize: buttonArrowSize,
                arrowSpacing: buttonContentGap,
                useButtonSLabel: true,
                padding: buttonPadding,
                backgroundColor: buttonBackgroundColor,
                foregroundColor: Colors.white,
                onTap: promotion.ctaUrl.trim().isEmpty
                    ? null
                    : () => _openCta(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
