import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_bottom_sheet_theme.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../core/localization/locale_utils.dart';
import '../../../../core/widgets/theme_switcher.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../../profile/presentation/providers/user_profile_provider.dart';
import '../../../profile/presentation/widgets/profile_avatar.dart';
import '../../../profile/presentation/widgets/profile_menu_item.dart';
import '../../../profile/presentation/widgets/profile_menu_section.dart';

/// What the customer picked in [QuickProfileSheet]; navigation happens in
/// the bottom bar after the sheet is closed.
enum QuickProfileAction { openProfile, myData, language, logout, login }

/// Press-and-hold on the profile tab: theme, language, account and logout
/// without opening the profile page.
class QuickProfileSheet extends ConsumerWidget {
  const QuickProfileSheet({super.key});

  static Future<QuickProfileAction?> show(BuildContext context) {
    return showModalBottomSheet<QuickProfileAction>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const QuickProfileSheet(),
    );
  }

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final session = ref.watch(authSessionProvider);
    final isAuthenticated = session.isAuthenticated;
    final profile = ref.watch(userProfileProvider);
    final name = profile.fullName.trim().isNotEmpty
        ? profile.fullName.trim()
        : (session.userName?.trim() ?? '');
    final phone = profile.phone.trim();

    void pick(QuickProfileAction action) => Navigator.of(context).pop(action);

    return DecoratedBox(
      decoration: AppBottomSheetTheme.sheetDecoration(context),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, bottom + 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (isAuthenticated) ...[
                  ProfileAvatar(imageUrl: profile.avatarPath, size: 48),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAuthenticated && name.isNotEmpty
                            ? name
                            : (isAuthenticated
                                      ? 'home.nav_profile'
                                      : 'home.nav_login')
                                  .tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textHeightBehavior: _textHeightBehavior,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                          color: palette.title,
                        ),
                      ),
                      if (isAuthenticated && phone.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          phone,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior: _textHeightBehavior,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.2,
                            color: palette.subtitle,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                AppBottomSheetTheme.closeButton(
                  context,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ProfileMenuSection(
              children: [
                const ProfileThemeToggle(),
                ProfileMenuItem(
                  iconPath: ResIcons.profileAppLanguage,
                  title: 'profile.app_language'.tr(),
                  subtitle: LocaleUtils.currentLanguageLabel(context),
                  onTap: () => pick(QuickProfileAction.language),
                ),
                if (isAuthenticated) ...[
                  ProfileMenuItem(
                    iconPath: ResIcons.profileMyData,
                    title: 'profile.my_data'.tr(),
                    subtitle: 'profile.my_data_subtitle'.tr(),
                    onTap: () => pick(QuickProfileAction.myData),
                  ),
                  ProfileMenuItem(
                    iconPath: ResIcons.profile,
                    title: 'quick_menu.all_settings'.tr(),
                    subtitle: 'quick_menu.all_settings_subtitle'.tr(),
                    onTap: () => pick(QuickProfileAction.openProfile),
                  ),
                  ProfileMenuItem(
                    iconPath: ResIcons.profileLogout,
                    title: 'profile.logout'.tr(),
                    subtitle: 'profile.logout_subtitle'.tr(),
                    onTap: () => pick(QuickProfileAction.logout),
                  ),
                ] else
                  ProfileMenuItem(
                    iconPath: ResIcons.profile,
                    title: 'home.nav_login'.tr(),
                    subtitle: 'quick_menu.login_subtitle'.tr(),
                    onTap: () => pick(QuickProfileAction.login),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
