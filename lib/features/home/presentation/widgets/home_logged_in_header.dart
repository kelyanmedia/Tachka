import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../../auth/presentation/widgets/circle_widget_surface.dart';
import '../../../user_status/data/models/user_status.dart';
import 'home_user_status_badge.dart';

class HomeLoggedInHeader extends StatelessWidget {
  const HomeLoggedInHeader({
    super.key,
    required this.userName,
    this.status,
    this.notificationCount = 0,
    this.onStatusTap,
    this.onNotificationTap,
  });

  final String userName;
  final UserStatus? status;
  final int notificationCount;
  final VoidCallback? onStatusTap;
  final VoidCallback? onNotificationTap;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'home.welcome_greeting'.tr(),
                textHeightBehavior: _textHeightBehavior,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0,
                  height: 1.1,
                  color: palette.title,
                ),
              ),
              Text(
                'home.welcome_name'.tr(namedArgs: {'name': userName}),
                textHeightBehavior: _textHeightBehavior,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0,
                  height: 1.1,
                  color: palette.title,
                ),
              ),
            ],
          ),
        ),
        if (status != null) ...[
          const SizedBox(width: 8),
          TapArea(
            onTap: onStatusTap,
            borderRadius: BorderRadius.circular(12),
            child: HomeUserStatusBadge(status: status!),
          ),
        ],
        const SizedBox(width: 12),
        Stack(
          clipBehavior: Clip.none,
          children: [
            CircleWidgetSurface(
              onTap: onNotificationTap,
              child: Center(
                child: SvgPicture.asset(
                  ResIcons.notification,
                  width: 20,
                  height: 20,
                  fit: BoxFit.contain,
                  colorFilter: ColorFilter.mode(
                    Theme.of(context).brightness == Brightness.dark
                        ? AppColors.white
                        : AppColors.black,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            if (notificationCount > 0)
              const Positioned(
                top: 10,
                right: 12,
                child: SizedBox(
                  width: 8,
                  height: 8,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color(0xFFFF3B30),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
