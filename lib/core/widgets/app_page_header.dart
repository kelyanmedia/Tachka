import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/widgets/app_back_arrow.dart';

/// iOS / Telegram-style top navigation bar:
/// back chevron, centered title, optional trailing actions.
class AppTelegramNavBar extends StatelessWidget {
  const AppTelegramNavBar({
    super.key,
    this.title = '',
    this.trailing,
    this.bottom,
    this.onBack,
  });

  final String title;
  final Widget? trailing;
  final Widget? bottom;
  final VoidCallback? onBack;

  static const height = 44.0;
  static const tint = Color(0xFF007AFF);

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tint = isDark ? CupertinoColors.activeBlue : AppTelegramNavBar.tint;

    return ColoredBox(
      color: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.only(top: topPadding),
            child: SizedBox(
              height: height,
              child: NavigationToolbar(
                leading: AppBackButton(
                  onPressed: onBack ?? () => context.pop(),
                ),
                middle: title.isEmpty
                    ? null
                    : Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        textHeightBehavior: _textHeightBehavior,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.4,
                          height: 1.2,
                        ),
                      ),
                trailing: trailing == null
                    ? null
                    : IconTheme(
                        data: IconThemeData(color: tint, size: 22),
                        child: DefaultTextStyle(
                          style: TextStyle(
                            color: tint,
                            fontSize: 17,
                            fontWeight: FontWeight.w400,
                          ),
                          child: trailing!,
                        ),
                      ),
              ),
            ),
          ),
          if (bottom != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: bottom!,
            ),
        ],
      ),
    );
  }
}

/// Flat header used on profile, blog, orders, notifications.
class AppFlatPageHeader extends StatelessWidget {
  const AppFlatPageHeader({
    super.key,
    required this.title,
    this.trailing,
    this.bottom,
  });

  final String title;
  final Widget? trailing;
  final Widget? bottom;

  static const horizontalPadding = 16.0;

  @override
  Widget build(BuildContext context) {
    return AppTelegramNavBar(
      title: title,
      trailing: trailing,
      bottom: bottom,
    );
  }
}

/// Header used on cart, checkout, categories.
class AppRoundedPageHeader extends StatelessWidget {
  const AppRoundedPageHeader({
    super.key,
    required this.title,
    this.borderRadius = 24,
    this.titleFontSize = 22,
    this.onBack,
  });

  final String title;
  final double borderRadius;
  final double titleFontSize;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return AppTelegramNavBar(
      title: title,
      onBack: onBack,
    );
  }
}
