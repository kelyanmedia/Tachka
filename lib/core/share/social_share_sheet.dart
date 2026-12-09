import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/router/app_navigator.dart';
import '../../app/theme/app_assets.dart';
import '../../app/theme/app_bottom_sheet_theme.dart';
import '../../app/theme/app_palette.dart';
import 'social_share.dart';

abstract final class SocialShareSheet {
  static Future<void> show({
    required BuildContext context,
    required String title,
    required String url,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _SocialShareSheet(
        title: title,
        url: url,
      ),
    );
  }
}

class _SocialShareSheet extends StatelessWidget {
  const _SocialShareSheet({
    required this.title,
    required this.url,
  });

  final String title;
  final String url;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  Future<void> _share(
    BuildContext context,
    SocialShareNetwork network,
  ) async {
    final shareContext = rootNavigatorKey.currentContext ?? context;
    Navigator.of(context).pop();
    await SocialShare.share(
      context: shareContext,
      network: network,
      title: title,
      url: url,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return DecoratedBox(
      decoration: AppBottomSheetTheme.sheetDecoration(context),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 20, 16, bottomPadding + 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'product.share'.tr(),
                    textHeightBehavior: _textHeightBehavior,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0,
                      height: 1.2,
                      color: palette.title,
                    ),
                  ),
                ),
                AppBottomSheetTheme.closeButton(context),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _NetworkButton(
                    iconPath: ResIcons.instagram,
                    label: 'Instagram',
                    onTap: () => _share(context, SocialShareNetwork.instagram),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _NetworkButton(
                    iconPath: ResIcons.telegram,
                    label: 'Telegram',
                    onTap: () => _share(context, SocialShareNetwork.telegram),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _NetworkButton(
                    iconPath: ResIcons.facebook,
                    label: 'Facebook',
                    onTap: () => _share(context, SocialShareNetwork.facebook),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NetworkButton extends StatelessWidget {
  const _NetworkButton({
    required this.iconPath,
    required this.label,
    required this.onTap,
  });

  final String iconPath;
  final String label;
  final VoidCallback onTap;

  static const iconSize = 28.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = AppBottomSheetTheme.isDark(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: AppBottomSheetTheme.cardBackgroundColor(context),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                SvgPicture.asset(
                  iconPath,
                  width: iconSize,
                  height: iconSize,
                  fit: BoxFit.contain,
                  colorFilter: ColorFilter.mode(
                    isDark ? palette.title : palette.subtitle,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  textHeightBehavior: _textHeightBehavior,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0,
                    height: 1,
                    color: isDark ? palette.title : palette.subtitle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
