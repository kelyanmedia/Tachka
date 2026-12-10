import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/theme_mode_notifier.dart';
import '../../../../app/theme/theme_switch_host.dart';
import '../../../../core/widgets/app_confirm_dialog.dart';
import '../../../../core/widgets/native_glass.dart';
import '../../../auth/presentation/actions/session_end_actions.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../wishlist/presentation/providers/wishlist_provider.dart';
import '../../../profile/presentation/providers/user_profile_provider.dart';
import 'glass_tab_bar.dart';
import 'quick_profile_menu.dart';

/// Bottom navigation.
///
/// iOS 26: system `UITabBar` (Liquid Glass) via [NativeGlassTabBar].
/// Android / iOS < 26: [GlassTabBar], a Flutter port of FabBar that copies
/// the iOS 26 bar's size, colours and lens behaviour.
class MainBottomNav extends ConsumerWidget {
  const MainBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const barHeight = GlassTabBar.height;

  /// FabBar `Constants.horizontalPadding` / `bottomPadding`.
  static const sidePadding = 21.0;
  static const bottomPadding = 21.0;

  /// Tablets: keep the capsule phone-sized instead of edge to edge.
  static const maxBarWidth = 500.0;

  /// Height of the system iOS 26 tab bar area (bar + home indicator zone).
  static double nativeBarHeight(BuildContext context) {
    return 62 + MediaQuery.viewPaddingOf(context).bottom;
  }

  static double horizontalInset(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    return math.max(sidePadding, (screenWidth - maxBarWidth) / 2);
  }

  /// Gap between the bar and the bottom screen edge.
  ///
  /// Like iOS, the bar floats 21 above the edge (over the gesture-handle
  /// zone). With Android's taller 3-button bar it sits above the buttons.
  static double bottomGapOf(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    if (bottomInset < 32) return math.max(bottomPadding, bottomInset);
    return bottomInset + 8;
  }

  /// Extra gap so scrolled content stops above the bar, not against it.
  static const scrollClearance = 16.0;

  static double overlayExtent(BuildContext context) {
    if (NativeGlass.isSupported) {
      return nativeBarHeight(context) + scrollClearance;
    }
    return barHeight + bottomGapOf(context) + scrollClearance;
  }

  static const _items = [
    _NavItem(
      iconPath: ResIcons.home,
      labelKey: 'home.nav_home',
      route: RouteNames.home,
    ),
    _NavItem(
      iconPath: ResIcons.catalog,
      labelKey: 'home.nav_catalog',
      route: RouteNames.catalog,
    ),
    _NavItem(
      iconPath: ResIcons.favorites,
      labelKey: 'home.nav_favorites',
      route: RouteNames.wishlist,
    ),
    _NavItem(
      iconPath: ResIcons.homeCart,
      labelKey: 'home.nav_cart',
      route: RouteNames.cart,
    ),
  ];

  static const _profileIndex = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAuthenticated = ref.watch(authSessionProvider).isAuthenticated;
    final cartCount = ref.watch(cartItemCountProvider);
    // Favorites show their count on the tab, like the cart.
    final wishlistCount = ref.watch(wishlistCountProvider);
    final avatarUrl = isAuthenticated
        ? ref.watch(userProfileProvider).avatarPath?.trim()
        : null;
    final profileImageUrl = (avatarUrl != null && avatarUrl.isNotEmpty)
        ? avatarUrl
        : null;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Same colours for both bars so iOS and Android look identical.
    final selectedColor = isDark
        ? AppPalette.gradient600Start
        : AppColors.brand100;
    final unselectedColor = isDark ? AppColors.white : AppColors.grey900;
    String badgeText(int count) =>
        count > 0 ? (count > 99 ? '99+' : '$count') : '';
    final cartBadge = badgeText(cartCount);
    final wishlistBadge = badgeText(wishlistCount);
    String badgeFor(String route) => switch (route) {
      RouteNames.cart => cartBadge,
      RouteNames.wishlist => wishlistBadge,
      _ => '',
    };
    final profileTitle = isAuthenticated
        ? (tabName(
                ref.watch(userProfileProvider).fullName,
                fallback: ref.watch(authSessionProvider).userName,
              ) ??
              'home.nav_profile'.tr())
        : 'home.nav_login'.tr();

    Future<void> openQuickMenu() async {
      final size = MediaQuery.sizeOf(context);
      final inset = horizontalInset(context);
      final barTop = NativeGlass.isSupported
          ? nativeBarHeight(context)
          : barHeight + bottomGapOf(context);
      final action = await QuickProfileMenu.show(
        context,
        anchorBottom: barTop + 6,
        anchorRight: inset,
      );
      if (action == null || !context.mounted) return;
      switch (action) {
        case QuickProfileAction.toggleTheme:
          // Let the menu fade out first: the theme switch snapshots the
          // screen for its reveal animation.
          await Future<void>.delayed(const Duration(milliseconds: 230));
          if (!context.mounted) return;
          void apply() => ref.read(themeModeProvider.notifier).toggle();
          final host = ThemeSwitchHost.of(context);
          final origin = Offset(
            size.width - inset - 32,
            size.height - barTop / 2,
          );
          if (host == null) {
            apply();
          } else {
            await host.switchTheme(origin: origin, apply: apply);
          }
        case QuickProfileAction.openProfile:
          if (currentIndex != _profileIndex) onTap(_profileIndex);
          context.go(RouteNames.profile);
        case QuickProfileAction.myData:
          context.push(RouteNames.myData);
        case QuickProfileAction.language:
          context.push(RouteNames.appLanguage);
        case QuickProfileAction.login:
          context.push(RouteNames.login);
        case QuickProfileAction.logout:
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
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(message)));
            },
          );
      }
    }

    void select(int index) {
      if (index == _profileIndex && !isAuthenticated) {
        context.push(RouteNames.login);
        return;
      }
      if (index == currentIndex) return;
      onTap(index);
      context.go(
        index == _profileIndex ? RouteNames.profile : _items[index].route,
      );
    }

    if (NativeGlass.isSupported) {
      return ColoredBox(
        color: const Color(0x00000000),
        child: SizedBox(
          height: nativeBarHeight(context),
          child: NativeGlassTabBar(
            isDark: isDark,
            selectedIndex: currentIndex,
            selectedColor: selectedColor,
            unselectedColor: unselectedColor,
            badgeColor: AppColors.brand100,
            items: [
              for (final item in _items)
                NativeTabItem(
                  iconAsset: item.iconPath,
                  title: item.labelKey.tr(),
                  badge: badgeFor(item.route),
                ),
              NativeTabItem(
                iconAsset: ResIcons.profile,
                title: profileTitle,
                imageUrl: profileImageUrl,
              ),
            ],
            onSelect: select,
            longPressIndex: _profileIndex,
            onLongPress: openQuickMenu,
          ),
        ),
      );
    }

    final sideInset = horizontalInset(context);

    return ColoredBox(
      color: const Color(0x00000000),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          sideInset,
          0,
          sideInset,
          bottomGapOf(context),
        ),
        child: SizedBox(
          height: barHeight,
          child: GlassTabBar(
            isDark: isDark,
            selectedIndex: currentIndex,
            activeColor: selectedColor,
            inactiveColor: unselectedColor,
            badgeColor: AppColors.brand100,
            items: [
              for (final item in _items)
                GlassTabItem(
                  iconAsset: item.iconPath,
                  title: item.labelKey.tr(),
                  badge: badgeFor(item.route),
                ),
              GlassTabItem(
                iconAsset: ResIcons.profile,
                title: profileTitle,
                imageUrl: profileImageUrl,
              ),
            ],
            onSelect: select,
            longPressIndex: _profileIndex,
            onLongPress: openQuickMenu,
          ),
        ),
      ),
    );
  }
}

/// Customer's first name for the profile tab, shortened so it fits under
/// the icon: «Александра» → «Александ…».
@visibleForTesting
String? tabName(String? fullName, {String? fallback, int maxChars = 9}) {
  String firstWord(String? raw) {
    final parts = (raw ?? '').trim().split(RegExp(r'\s+'));
    return parts.isEmpty ? '' : parts.first;
  }

  var name = firstWord(fullName);
  if (name.isEmpty) name = firstWord(fallback);
  if (name.isEmpty) return null;
  final chars = name.characters;
  if (chars.length <= maxChars) return name;
  return '${chars.take(maxChars - 1)}…';
}

class _NavItem {
  const _NavItem({
    required this.iconPath,
    required this.labelKey,
    required this.route,
  });

  final String iconPath;
  final String labelKey;
  final String route;
}
