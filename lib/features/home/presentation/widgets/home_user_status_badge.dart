import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/images/network_image_cache.dart';
import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../user_status/data/models/user_status.dart';

class HomeUserStatusBadge extends StatelessWidget {
  const HomeUserStatusBadge({
    super.key,
    required this.status,
  });

  final UserStatus status;

  static const carIconWidth = 40.0;
  static const carIconHeight = 24.0;
  static const labelFontSize = 12.0;
  static const goldLabelColor = Color(0xFFC09360);

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    if (!status.kind.showsCarIcon) {
      return const SizedBox.shrink();
    }

    final labelColor =
        status.kind.isGold ? goldLabelColor : palette.muted;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StatusCarIcon(status: status),
        const SizedBox(height: 2),
        Text(
          _resolveLabel(status),
          textHeightBehavior: _textHeightBehavior,
          style: TextStyle(
            fontSize: labelFontSize,
            fontWeight: FontWeight.w400,
            letterSpacing: 0,
            height: 1,
            color: labelColor,
          ),
        ),
      ],
    );
  }
}

class _StatusCarIcon extends StatelessWidget {
  const _StatusCarIcon({required this.status});

  final UserStatus status;

  @override
  Widget build(BuildContext context) {
    final iconUrl = status.iconUrl;
    if (iconUrl != null && iconUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: iconUrl,
        width: HomeUserStatusBadge.carIconWidth,
        height: HomeUserStatusBadge.carIconHeight,
        fit: BoxFit.contain,
        memCacheWidth: NetworkImageCache.pixels(
          context,
          HomeUserStatusBadge.carIconWidth,
        ),
        maxWidthDiskCache: NetworkImageCache.pixels(
          context,
          HomeUserStatusBadge.carIconWidth,
        ),
        errorWidget: (_, _, _) => _LocalStatusCarIcon(kind: status.kind),
      );
    }

    return _LocalStatusCarIcon(kind: status.kind);
  }
}

class _LocalStatusCarIcon extends StatelessWidget {
  const _LocalStatusCarIcon({required this.kind});

  final UserStatusKind kind;

  @override
  Widget build(BuildContext context) {
    final asset = switch (kind) {
      UserStatusKind.start => ResImages.statusStart,
      UserStatusKind.silver => ResImages.statusSilver,
      UserStatusKind.gold => ResImages.statusGold,
      UserStatusKind.unknown => null,
    };

    if (asset == null) {
      return const SizedBox(
        width: HomeUserStatusBadge.carIconWidth,
        height: HomeUserStatusBadge.carIconHeight,
      );
    }

    return Image.asset(
      asset,
      width: HomeUserStatusBadge.carIconWidth,
      height: HomeUserStatusBadge.carIconHeight,
      fit: BoxFit.contain,
    );
  }
}

String _resolveLabel(UserStatus status) {
  if (status.label.isNotEmpty) {
    return status.label;
  }

  return switch (status.kind) {
    UserStatusKind.start => 'home.status_start'.tr(),
    UserStatusKind.silver => 'home.status_silver'.tr(),
    UserStatusKind.gold => 'home.status_gold'.tr(),
    UserStatusKind.unknown => '',
  };
}
