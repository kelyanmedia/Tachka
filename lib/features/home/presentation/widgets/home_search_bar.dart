import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_palette.dart';

class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({super.key});

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return GestureDetector(
      onTap: () => context.push(RouteNames.search),
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 36,
        decoration: BoxDecoration(
          color: palette.fieldFill,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        child: Row(
          children: [
            SvgPicture.asset(
              ResIcons.search,
              width: 16,
              height: 16,
              colorFilter: ColorFilter.mode(
                palette.fieldHint,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'home.search'.tr(),
              textHeightBehavior: _textHeightBehavior,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                letterSpacing: 0,
                height: 1,
                color: palette.fieldHint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
