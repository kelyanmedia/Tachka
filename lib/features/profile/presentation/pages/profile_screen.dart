import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/localization/locale_utils.dart';
import '../../../../core/widgets/app_confirm_dialog.dart';
import '../../../../core/widgets/theme_switcher.dart';
import '../../../auth/presentation/widgets/circle_widget_surface.dart';
import '../../../auth/presentation/actions/session_end_actions.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../../main/presentation/widgets/main_bottom_nav.dart';
import '../../../notifications/providers/notifications_provider.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/profile_menu_item.dart';
import '../widgets/profile_menu_section.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const sectionSpacing = 8.0;
  static const horizontalPadding = 16.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authSession = ref.watch(authSessionProvider);
    final profile = ref.watch(userProfileProvider);
    final profileName = profile.fullName.trim();
    final userName = profileName.isNotEmpty
        ? profileName
        : (authSession.userName ?? 'home.default_user_name'.tr());
    final currentLanguage = LocaleUtils.currentLanguageLabel(context);

    return Scaffold(
      backgroundColor: context.scaffoldFill,
      body: SafeArea(
        bottom: false,
        child: _FixedProfileBar(
          header: _ProfileHeader(
            userName: userName,
            avatarUrl: profile.avatarPath,
            unreadNotificationsCount: ref
                .watch(unreadNotificationsCountProvider)
                .maybeWhen(data: (count) => count, orElse: () => 0),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
            ProfileMenuSection(
              children: [
                ProfileMenuItem(
                  iconPath: ResIcons.profileMyData,
                  title: 'profile.my_data'.tr(),
                  subtitle: 'profile.my_data_subtitle'.tr(),
                  onTap: () => context.push(RouteNames.myData),
                ),
                ProfileMenuItem(
                  iconPath: ResIcons.profileMyOrders,
                  title: 'profile.my_orders'.tr(),
                  subtitle: 'profile.my_orders_subtitle'.tr(),
                  onTap: () => context.push(RouteNames.myOrders),
                ),
                ProfileMenuItem(
                  iconPath: ResIcons.profilePromoCodes,
                  title: 'profile.promo_codes'.tr(),
                  subtitle: 'profile.promo_codes_subtitle'.tr(),
                  onTap: () => context.push(RouteNames.myPromoCodes),
                ),
                ProfileMenuItem(
                  iconPath: ResIcons.profileDeliveryAddresses,
                  title: 'profile.delivery_addresses'.tr(),
                  subtitle: 'profile.delivery_addresses_subtitle'.tr(),
                  onTap: () => context.push(RouteNames.myAddresses),
                ),
                ProfileMenuItem(
                  iconPath: ResIcons.profileMyReviews,
                  title: 'profile.my_reviews'.tr(),
                  subtitle: 'profile.my_reviews_subtitle'.tr(),
                  onTap: () => context.push(RouteNames.myReviews),
                ),
                ProfileMenuItem(
                  iconPath: ResIcons.profileBlog,
                  title: 'profile.blog'.tr(),
                  subtitle: 'profile.blog_subtitle'.tr(),
                  onTap: () => context.push(RouteNames.blog),
                ),
              ],
            ),
            const SizedBox(height: sectionSpacing),
            ProfileMenuSection(
              children: [
                ProfileMenuItem(
                  iconPath: ResIcons.profileContactUs,
                  title: 'profile.contact_us'.tr(),
                  subtitle: 'profile.contact_us_subtitle'.tr(),
                  onTap: () => context.push(RouteNames.contactUs),
                ),
                ProfileMenuItem(
                  iconPath: ResIcons.profileAboutApp,
                  title: 'profile.about_app'.tr(),
                  subtitle: 'profile.about_app_subtitle'.tr(),
                  onTap: () => context.push(RouteNames.aboutApp),
                ),
                ProfileMenuItem(
                  iconPath: ResIcons.profileAppLanguage,
                  title: 'profile.app_language'.tr(),
                  subtitle: currentLanguage,
                  onTap: () => context.push(RouteNames.appLanguage),
                ),
                const ProfileThemeToggle(),
                ProfileMenuItem(
                  iconPath: ResIcons.profileLogout,
                  title: 'profile.logout'.tr(),
                  subtitle: 'profile.logout_subtitle'.tr(),
                  onTap: () => _confirmLogout(context, ref),
                ),
              ],
            ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      message: 'profile.logout_confirm'.tr(),
    );

    if (confirmed != true || !context.mounted) return;

    await performLogout(
      context,
      ref,
      onError: (message) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      },
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.userName,
    required this.avatarUrl,
    required this.unreadNotificationsCount,
  });

  final String userName;
  final String? avatarUrl;
  final int unreadNotificationsCount;

  static const avatarSize = 48.0;
  static const notificationIconSize = 20.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final nameColor = palette.title;

    return Row(
      children: [
        ProfileAvatar(
          imageUrl: avatarUrl,
          size: avatarSize,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            userName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textHeightBehavior: ProfileScreen._textHeightBehavior,
            style: AppTextStyles.h6.copyWith(color: nameColor),
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            CircleWidgetSurface(
              onTap: () => context.push(RouteNames.notifications),
              // Center gives the SVG loose constraints so width/height stick
              // (InkWell otherwise forces ~40×40 inside the 56 circle).
              child: Center(
                child: SvgPicture.asset(
                  ResIcons.notification,
                  width: notificationIconSize,
                  height: notificationIconSize,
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
            if (unreadNotificationsCount > 0)
              Positioned(
                top: 10,
                right: 12,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF3B30),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _FixedProfileBar extends StatefulWidget {
  const _FixedProfileBar({
    required this.header,
    required this.child,
  });

  final Widget header;
  final Widget child;

  @override
  State<_FixedProfileBar> createState() => _FixedProfileBarState();
}

class _FixedProfileBarState extends State<_FixedProfileBar> {
  final _key = GlobalKey();
  double _barHeight = 76;

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _publish());

    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.only(
            top: _barHeight,
            bottom: MainBottomNav.overlayExtent(context),
          ),
          child: widget.child,
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: NotificationListener<SizeChangedLayoutNotification>(
            onNotification: (_) {
              WidgetsBinding.instance.addPostFrameCallback((_) => _publish());
              return false;
            },
            child: SizeChangedLayoutNotifier(
              child: KeyedSubtree(
                key: _key,
                child: Material(
                  color: context.palette.background,
                  surfaceTintColor: Colors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      ProfileScreen.horizontalPadding,
                      4,
                      ProfileScreen.horizontalPadding,
                      16,
                    ),
                    child: widget.header,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _publish() {
    final height = _key.currentContext?.size?.height;
    if (!mounted || height == null || height == _barHeight) return;
    setState(() => _barHeight = height);
  }
}
