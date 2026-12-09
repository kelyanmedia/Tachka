import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../../config/presentation/providers/remote_config_provider.dart';
import '../../../banners/presentation/providers/banners_provider.dart';
import '../../../blog/providers/blog_provider.dart';
import '../../../brands/presentation/providers/brands_provider.dart';
import '../../../notifications/providers/notifications_provider.dart';
import '../../../user_status/presentation/providers/user_status_provider.dart';
import '../../../main/presentation/widgets/main_bottom_nav.dart';
import '../providers/home_products_provider.dart';
import '../theme/home_layout.dart';
import '../widgets/home_blog_section.dart';
import '../widgets/home_brands_row.dart';
import '../widgets/home_guest_header.dart';
import '../widgets/home_logged_in_header.dart';
import '../widgets/home_loading_shimmer.dart';
import '../widgets/home_product_sections.dart';
import '../widgets/home_promo_carousel.dart';
import '../widgets/home_search_bar.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  final _scrollController = ScrollController();
  double _appBarHeight = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshHomeFeed());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshHomeFeed();
    }
  }

  /// Home sections come from `/v1/home` (the same Billz-backed lists as the site).
  /// Reload them whenever Home is opened so a stale session cannot keep old cards.
  void _refreshHomeFeed() {
    if (!mounted) return;
    if (ref.read(homeFeedProvider).isLoading) return;
    ref.invalidate(homeFeedProvider);
  }

  Future<void> _onRefresh() async {
    ref.invalidate(bannersProvider);
    ref.invalidate(brandsProvider);
    ref.invalidate(homeFeedProvider);
    ref.invalidate(blogArticlesProvider);

    final isGuest = ref.read(authSessionProvider).isGuest;
    if (!isGuest) {
      ref.invalidate(notificationsProvider);
      ref.invalidate(userStatusProvider);
    }

    await Future.wait([
      _awaitIgnore(ref.read(bannersProvider.future)),
      _awaitIgnore(ref.read(brandsProvider.future)),
      _awaitIgnore(ref.read(homeFeedProvider.future)),
      _awaitIgnore(ref.read(blogArticlesProvider.future)),
      if (!isGuest) ...[
        _awaitIgnore(ref.read(notificationsProvider.future)),
        _awaitIgnore(ref.read(userStatusProvider.future)),
      ],
    ]);
  }

  Future<void> _awaitIgnore(Future<dynamic> future) async {
    try {
      await future;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final authSession = ref.watch(authSessionProvider);
    final notificationCount = authSession.isGuest
        ? 0
        : ref.watch(unreadNotificationsCountProvider).asData?.value ?? 0;
    final userStatus = authSession.isGuest
        ? null
        : ref.watch(userStatusProvider).asData?.value;
    final bannersAsync = ref.watch(bannersProvider);
    final supportPhone =
        ref.watch(remoteConfigProvider).asData?.value.supportPhone.trim() ??
            '';

    final header = authSession.isGuest
        ? const HomeGuestHeader()
        : HomeLoggedInHeader(
            userName: authSession.userName ?? 'home.default_user_name'.tr(),
            status: userStatus,
            notificationCount: notificationCount,
            onStatusTap: () => context.push(RouteNames.status),
            onNotificationTap: () => context.push(RouteNames.notifications),
          );
    final barExtent = _appBarHeight > 0
        ? _appBarHeight
        : (authSession.isGuest ? 140.0 : 124.0);

    return Scaffold(
      backgroundColor: context.scaffoldFill,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            RefreshIndicator(
              color: context.palette.accent,
              edgeOffset: barExtent,
              onRefresh: _onRefresh,
              child: CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                clipBehavior: Clip.hardEdge,
                slivers: [
                  SliverToBoxAdapter(
                    child: SizedBox(height: barExtent),
                  ),
                  SliverToBoxAdapter(
                    child: bannersAsync.when(
                      skipLoadingOnReload: true,
                      skipLoadingOnRefresh: true,
                      data: (banners) => banners.isEmpty
                          ? const SizedBox.shrink()
                          : HomePromoCarousel(banners: banners),
                      loading: () => HomeLoadingShimmer.banner(context),
                      error: (_, _) => const SizedBox.shrink(),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      HomeLayout.screenHorizontalPadding,
                      16,
                      HomeLayout.screenHorizontalPadding,
                      MainBottomNav.overlayExtent(context),
                    ),
                    sliver: const SliverList(
                      delegate: SliverChildListDelegate.fixed([
                        HomeBrandsRow(),
                        SizedBox(height: 16),
                        HomeProductSections(),
                        _HomeBlogBlock(),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _MeasureSize(
                onChanged: (size) {
                  if (!mounted || size.height == _appBarHeight) return;
                  setState(() => _appBarHeight = size.height);
                },
                child: Material(
                  color: context.palette.background,
                  surfaceTintColor: Colors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      HomeLayout.screenHorizontalPadding,
                      4,
                      HomeLayout.screenHorizontalPadding,
                      16,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        header,
                        const SizedBox(height: 8),
                        const HomeSearchBar(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 16,
              bottom: MainBottomNav.overlayExtent(context) + 12,
              child: _HomeQuickContact(phone: supportPhone),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeQuickContact extends StatelessWidget {
  const _HomeQuickContact({required this.phone});

  final String phone;

  Future<void> _open(BuildContext context) async {
    final digits = phone.replaceAll(RegExp(r'[^\d+]'), '');
    if (digits.isNotEmpty) {
      final launched = await launchUrl(Uri(scheme: 'tel', path: digits));
      if (launched || !context.mounted) return;
    }
    if (!context.mounted) return;
    context.push(RouteNames.contactUs);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.brand100,
      elevation: 4,
      shadowColor: const Color(0x33000000),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => _open(context),
        child: const SizedBox(
          width: 56,
          height: 56,
          child: Icon(Icons.phone_rounded, color: AppColors.white, size: 26),
        ),
      ),
    );
  }
}

class _HomeBlogBlock extends ConsumerWidget {
  const _HomeBlogBlock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articles = ref.watch(blogArticlesProvider);

    return articles.when(
      skipLoadingOnReload: true,
      skipLoadingOnRefresh: true,
      data: (posts) {
        if (posts.isEmpty) return const SizedBox.shrink();
        return Column(
          children: [
            const SizedBox(height: HomeLayout.sectionSpacing),
            HomeBlogSection(posts: posts),
          ],
        );
      },
      loading: () => Column(
        children: [
          const SizedBox(height: HomeLayout.sectionSpacing),
          HomeLoadingShimmer.blog(context),
        ],
      ),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _MeasureSize extends StatefulWidget {
  const _MeasureSize({
    required this.onChanged,
    required this.child,
  });

  final ValueChanged<Size> onChanged;
  final Widget child;

  @override
  State<_MeasureSize> createState() => _MeasureSizeState();
}

class _MeasureSizeState extends State<_MeasureSize> {
  final _key = GlobalKey();
  Size? _lastSize;

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _publish());
    return NotificationListener<SizeChangedLayoutNotification>(
      onNotification: (_) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _publish());
        return false;
      },
      child: SizeChangedLayoutNotifier(
        child: KeyedSubtree(
          key: _key,
          child: widget.child,
        ),
      ),
    );
  }

  void _publish() {
    final size = _key.currentContext?.size;
    if (!mounted || size == null || size == _lastSize) return;
    _lastSize = size;
    widget.onChanged(size);
  }
}
