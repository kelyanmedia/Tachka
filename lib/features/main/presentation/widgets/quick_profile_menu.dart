import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/theme_mode_notifier.dart';
import '../../../../core/localization/locale_utils.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../../profile/presentation/providers/user_profile_provider.dart';
import '../../../profile/presentation/widgets/profile_avatar.dart';

/// What the customer picked in [QuickProfileMenu]; the bottom bar acts on it
/// after the menu has closed.
enum QuickProfileAction {
  openProfile,
  toggleTheme,
  language,
  myData,
  logout,
  login,
}

/// Telegram-style pop-up over the profile tab (press and hold): account,
/// theme, language, settings, log out. Every item closes the menu.
class QuickProfileMenu extends ConsumerWidget {
  const QuickProfileMenu({super.key});

  static const width = 264.0;

  /// [anchorBottom]: distance from the screen bottom to the menu's bottom
  /// edge; [anchorRight]: distance from the right edge (the profile tab).
  static Future<QuickProfileAction?> show(
    BuildContext context, {
    required double anchorBottom,
    required double anchorRight,
  }) {
    return showGeneralDialog<QuickProfileAction>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.25),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, _, _) => Stack(
        children: [
          Positioned(
            right: anchorRight,
            bottom: anchorBottom,
            child: const QuickProfileMenu(),
          ),
        ],
      ),
      transitionBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: ScaleTransition(
            alignment: Alignment.bottomRight,
            scale: Tween(begin: 0.6, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.white : AppColors.black;
    final mutedColor = isDark ? AppColors.grey400 : AppColors.grey700;
    final dividerColor = isDark
        ? AppColors.white.withValues(alpha: 0.10)
        : AppColors.black.withValues(alpha: 0.08);

    final session = ref.watch(authSessionProvider);
    final isAuthenticated = session.isAuthenticated;
    final profile = ref.watch(userProfileProvider);
    final name = profile.fullName.trim().isNotEmpty
        ? profile.fullName.trim()
        : (session.userName?.trim() ?? '');
    final themeMode = ref.watch(themeModeProvider).value ?? ThemeMode.system;
    final darkNow = ThemeModeNotifier.resolvesDark(themeMode);

    void pick(QuickProfileAction action) => Navigator.of(context).pop(action);

    Widget item({
      required IconData icon,
      required String label,
      required QuickProfileAction action,
      String? trailing,
      Color? color,
    }) {
      final tint = color ?? textColor;
      return _MenuRow(
        onTap: () => pick(action),
        leading: Icon(icon, size: 22, color: tint),
        label: label,
        labelColor: tint,
        trailing: trailing,
        trailingColor: mutedColor,
      );
    }

    final divider = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Container(height: 0.6, color: dividerColor),
    );

    return Material(
      type: MaterialType.transparency,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.18),
              blurRadius: 32,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xEB2B2B2E)
                    : const Color(0xF5FFFFFF),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: dividerColor, width: 0.6),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isAuthenticated) ...[
                      _MenuRow(
                        onTap: () => pick(QuickProfileAction.openProfile),
                        leading: ProfileAvatar(
                          imageUrl: profile.avatarPath,
                          size: 28,
                        ),
                        label: name.isNotEmpty ? name : 'home.nav_profile'.tr(),
                        labelColor: textColor,
                        labelWeight: FontWeight.w600,
                      ),
                      divider,
                    ],
                    item(
                      icon: darkNow
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      label:
                          (darkNow
                                  ? 'quick_menu.light_mode'
                                  : 'quick_menu.dark_mode')
                              .tr(),
                      action: QuickProfileAction.toggleTheme,
                    ),
                    item(
                      icon: Icons.language_rounded,
                      label: 'profile.app_language'.tr(),
                      trailing: LocaleUtils.currentLanguageLabel(context),
                      action: QuickProfileAction.language,
                    ),
                    if (isAuthenticated) ...[
                      item(
                        icon: Icons.person_outline_rounded,
                        label: 'profile.my_data'.tr(),
                        action: QuickProfileAction.myData,
                      ),
                      item(
                        icon: Icons.settings_outlined,
                        label: 'quick_menu.settings'.tr(),
                        action: QuickProfileAction.openProfile,
                      ),
                      divider,
                      item(
                        icon: Icons.logout_rounded,
                        label: 'profile.logout'.tr(),
                        action: QuickProfileAction.logout,
                        color: const Color(0xFFFF453A),
                      ),
                    ] else
                      item(
                        icon: Icons.login_rounded,
                        label: 'home.nav_login'.tr(),
                        action: QuickProfileAction.login,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.onTap,
    required this.leading,
    required this.label,
    required this.labelColor,
    this.labelWeight = FontWeight.w400,
    this.trailing,
    this.trailingColor,
  });

  final VoidCallback onTap;
  final Widget leading;
  final String label;
  final Color labelColor;
  final FontWeight labelWeight;
  final String? trailing;
  final Color? trailingColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        child: Row(
          children: [
            SizedBox(width: 28, height: 28, child: Center(child: leading)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.2,
                  fontWeight: labelWeight,
                  color: labelColor,
                ),
              ),
            ),
            if (trailing != null && trailing!.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(
                trailing!,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.2,
                  color: trailingColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
