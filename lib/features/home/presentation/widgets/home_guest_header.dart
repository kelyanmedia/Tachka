import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../auth/presentation/theme/auth_theme.dart';

class HomeGuestHeader extends StatelessWidget {
  const HomeGuestHeader({super.key});

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: () => context.push(RouteNames.login),
      borderRadius: BorderRadius.circular(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'home.auth_title'.tr(),
                  textHeightBehavior: _textHeightBehavior,
                  style: AppTextStyles.h1.copyWith(
                    color: palette.title,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'home.auth_subtitle'.tr(),
                  textHeightBehavior: _textHeightBehavior,
                  softWrap: true,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body1.copyWith(
                    color: isDark ? palette.body : AppColors.grey600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AuthTheme.circleWidgetGap),
          Container(
            width: AuthTheme.circleWidgetSize,
            height: AuthTheme.circleWidgetSize,
            padding: AuthTheme.circleWidgetPadding,
            decoration: BoxDecoration(
              color: AppColors.brand100,
              borderRadius: BorderRadius.circular(AuthTheme.primaryButtonRadius),
              boxShadow: AuthTheme.commonEffectShadows,
            ),
            alignment: Alignment.center,
            child: SvgPicture.asset(
              ResIcons.profileOutline,
              width: 24,
              height: 24,
              fit: BoxFit.contain,
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
