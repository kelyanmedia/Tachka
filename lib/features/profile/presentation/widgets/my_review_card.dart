import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/images/network_image_cache.dart';
import '../../../../core/widgets/section_arrow_icon.dart';
import '../../../auth/presentation/theme/auth_theme.dart';
import '../models/user_review.dart';

class MyReviewCard extends StatelessWidget {
  const MyReviewCard({
    super.key,
    required this.review,
    this.onOpenReview,
  });

  final UserReview review;
  final VoidCallback? onOpenReview;

  static const cardRadius = 24.0;
  static const cardPadding = 16.0;
  static const sectionGap = 16.0;
  static const imageSize = 61.0;
  static const imageRadius = 8.0;
  static const imagePadding = 4.0;
  static const headerTextGap = 16.0;
  static const headerStarsGap = 8.0;
  static const titleToLabelGap = 4.0;
  static const labelToBodyGap = 16.0;
  static const goToReviewHeight = 40.0;
  static const goToReviewRadius = 16.0;
  static const goToReviewMaxWidth = 420.0;
  static const goToReviewPadding = EdgeInsets.fromLTRB(12, 4, 12, 4);
  static const goToReviewGap = 8.0;
  static const starSize = 16.0;
  static const starGap = 2.0;

  static const accentColor = AppColors.brand100;
  static const pendingColor = AppColors.brand100;
  static const rejectedColor = AppColors.error;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  Color _statusColor(bool isDark) {
    if (review.isRejected) return rejectedColor;
    if (review.isPending) return pendingColor;
    return isDark ? AppColors.grey500 : AppColors.grey500;
  }

  String _labelText() {
    final statusLabel = review.statusLabel.trim();
    if (statusLabel.isNotEmpty) return statusLabel;
    return 'profile.my_review_label'.tr();
  }

  Widget _buildImage(BuildContext context, AppPalette palette, bool isDark) {
    final image = review.isNetworkImage
        ? CachedNetworkImage(
            imageUrl: review.imagePath,
            fit: BoxFit.contain,
            memCacheWidth: NetworkImageCache.pixels(context, imageSize),
            maxWidthDiskCache: NetworkImageCache.pixels(context, imageSize),
            errorWidget: (context, url, error) => Image.asset(
              ResImages.product1,
              fit: BoxFit.contain,
            ),
          )
        : Image.asset(
            review.imagePath.isNotEmpty ? review.imagePath : ResImages.product1,
            fit: BoxFit.contain,
          );

    return ClipRRect(
      borderRadius: BorderRadius.circular(imageRadius),
      child: Container(
        width: imageSize,
        height: imageSize,
        color: isDark ? palette.chipBackground : AppColors.grey100,
        alignment: Alignment.center,
        child: Padding(
          padding: const EdgeInsets.all(imagePadding),
          child: image,
        ),
      ),
    );
  }

  Widget _buildTitle(bool isDark, AppPalette palette) {
    return Text(
      review.title.isNotEmpty
          ? review.title
          : 'profile.my_review_label'.tr(),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textHeightBehavior: _textHeightBehavior,
      style: AppTextStyles.h7.copyWith(
        height: 1.2,
        letterSpacing: 16 * -0.02,
        color: palette.title,
      ),
    );
  }

  Widget _buildBodyText(bool isDark, AppPalette palette) {
    return Text(
      review.text,
      textHeightBehavior: _textHeightBehavior,
      style: AppTextStyles.body1.copyWith(
        color: palette.body,
      ),
    );
  }

  Widget _buildContentColumn(bool isDark, AppPalette palette) {
    final rejection = review.rejectionReason?.trim();
    final adminReply = review.adminReply?.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildTitle(isDark, palette)),
            const SizedBox(width: headerStarsGap),
            _buildStars(isDark, palette),
          ],
        ),
        const SizedBox(height: titleToLabelGap),
        _buildLabel(isDark, palette),
        if (review.text.isNotEmpty) ...[
          const SizedBox(height: labelToBodyGap),
          _buildBodyText(isDark, palette),
        ],
        if (rejection != null && rejection.isNotEmpty) ...[
          const SizedBox(height: sectionGap),
          Text(
            '${'profile.review_rejection_label'.tr()} $rejection',
            textHeightBehavior: _textHeightBehavior,
            style: AppTextStyles.caption.copyWith(
              color: rejectedColor,
            ),
          ),
        ],
        if (adminReply != null && adminReply.isNotEmpty) ...[
          const SizedBox(height: sectionGap),
          Text(
            '${'profile.review_admin_reply_label'.tr()} $adminReply',
            textHeightBehavior: _textHeightBehavior,
            style: AppTextStyles.caption.copyWith(
              color: isDark ? palette.body : AppColors.grey500,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildLabel(bool isDark, AppPalette palette) {
    return Text(
      _labelText(),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textHeightBehavior: _textHeightBehavior,
      style: AppTextStyles.caption.copyWith(
        color: review.isPending || review.isRejected
            ? _statusColor(isDark)
            : (isDark ? palette.body : AppColors.grey500),
      ),
    );
  }

  Widget _buildStars(bool isDark, AppPalette palette) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final isFilled = index < review.rating;

        return Padding(
          padding: EdgeInsets.only(left: index == 0 ? 0 : starGap),
          child: Icon(
            Icons.star_rounded,
            size: starSize,
            color: isFilled
                ? accentColor
                : (isDark ? palette.border : AppColors.grey200),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canOpenReview =
        onOpenReview != null && review.productSlug.trim().isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: isDark ? palette.chipBackground : AppColors.white,
        borderRadius: BorderRadius.circular(cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImage(context, palette, isDark),
              const SizedBox(width: headerTextGap),
              Expanded(child: _buildContentColumn(isDark, palette)),
            ],
          ),
          if (canOpenReview) ...[
            const SizedBox(height: sectionGap),
            Align(
              alignment: Alignment.center,
              child: _GoToReviewButton(
                enabled: true,
                isDark: isDark,
                palette: palette,
                onTap: onOpenReview!,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GoToReviewButton extends StatelessWidget {
  const _GoToReviewButton({
    required this.enabled,
    required this.isDark,
    required this.palette,
    required this.onTap,
  });

  final bool enabled;
  final bool isDark;
  final AppPalette palette;
  final VoidCallback onTap;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(MyReviewCard.goToReviewRadius);

    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: MyReviewCard.goToReviewMaxWidth,
      ),
      child: IntrinsicWidth(
        child: Container(
          height: MyReviewCard.goToReviewHeight,
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: enabled && !isDark
                ? const [AuthTheme.secondaryButtonShadow]
                : null,
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: enabled ? onTap : null,
                borderRadius: radius,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    gradient: enabled && !isDark
                        ? AuthTheme.commonEffectGradient(
                            width: MyReviewCard.goToReviewMaxWidth,
                            height: MyReviewCard.goToReviewHeight,
                          )
                        : null,
                    color: isDark
                        ? palette.surface
                        : (enabled ? null : AppColors.grey200),
                  ),
                  child: Padding(
                    padding: MyReviewCard.goToReviewPadding,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'profile.go_to_review'.tr(),
                          textHeightBehavior: _textHeightBehavior,
                          style: AppTextStyles.body1.copyWith(
                            color: palette.body,
                          ),
                        ),
                        const SizedBox(width: MyReviewCard.goToReviewGap),
                        SectionArrowIcon(
                          size: 20,
                          color: palette.title,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
