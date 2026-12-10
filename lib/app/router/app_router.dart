import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/app_toast.dart';
import '../../features/auth/presentation/models/auth_otp_payload.dart';
import '../../features/auth/presentation/models/reset_password_payload.dart';
import '../../features/auth/presentation/pages/authorization_screen.dart';
import '../../features/auth/presentation/pages/password_recovery_screen.dart';
import '../../features/auth/presentation/pages/registration_screen.dart';
import '../../features/auth/presentation/pages/reset_password_screen.dart';
import '../../features/auth/presentation/pages/sms_code_screen.dart';
import '../../features/blog/presentation/pages/blog_detail_screen.dart';
import '../../features/blog/presentation/pages/blog_screen.dart';
import '../../features/cart/presentation/pages/cart_screen.dart';
import '../../features/catalog/presentation/pages/catalog_screen.dart';
import '../../features/categories/presentation/models/category_filter_state.dart';
import '../../features/categories/presentation/pages/category_detail_screen.dart';
import '../../features/categories/presentation/pages/category_filter_screen.dart';
import '../../features/products/presentation/providers/catalog_filters_provider.dart';
import '../../features/checkout/presentation/models/map_picker_payload.dart';
import '../../features/checkout/presentation/models/payment_result_payload.dart';
import '../../features/checkout/presentation/models/selected_map_location.dart';
import '../../features/checkout/presentation/models/status_checkout_args.dart';
import '../../features/checkout/presentation/pages/checkout_screen.dart';
import '../../features/checkout/presentation/pages/payment_completed_screen.dart';
import '../../features/checkout/presentation/pages/map_picker_screen.dart';
import '../../features/home/presentation/models/home_models.dart';
import '../../features/home/presentation/pages/home_screen.dart';
import '../../features/home/presentation/providers/home_products_provider.dart';
import '../../features/home/presentation/widgets/product_detail_sheet.dart';
import '../../features/loyalty/presentation/pages/status_purchase_screen.dart';
import '../../features/loyalty/presentation/pages/status_screen.dart';
import '../../features/loyalty/data/models/loyalty_tier.dart';
import '../../features/main/presentation/pages/main_shell_screen.dart';
import '../../features/notifications/presentation/pages/notifications_screen.dart';
import '../../features/onboarding/presentation/pages/onboarding_screen.dart';
import '../../features/profile/presentation/pages/about_app_screen.dart';
import '../../features/profile/presentation/pages/app_language_screen.dart';
import '../../features/profile/presentation/pages/contact_us_screen.dart';
import '../../features/profile/presentation/pages/my_addresses_screen.dart';
import '../../features/profile/presentation/pages/my_data_screen.dart';
import '../../features/profile/presentation/pages/my_orders_screen.dart';
import '../../features/profile/presentation/pages/my_promo_codes_screen.dart';
import '../../features/profile/presentation/pages/my_reviews_screen.dart';
import '../../features/orders/presentation/pages/order_tracking_screen.dart';
import '../../features/profile/presentation/pages/order_detail_screen.dart';
import '../../features/profile/presentation/pages/profile_screen.dart';
import '../../features/profile/presentation/pages/promo_code_detail_screen.dart';
import '../../features/search/presentation/pages/search_screen.dart';
import '../../features/wishlist/presentation/pages/wishlist_screen.dart';
import '../../features/auth/presentation/providers/auth_session_provider.dart';
import '../../features/onboarding/presentation/providers/onboarding_provider.dart';
import 'app_navigator.dart';
import 'app_route_observer.dart';
import 'route_names.dart';
import 'tab_slide_transition.dart';
import '../theme/app_dark_page_backdrop.dart';

Widget _darkPage(Widget child, {bool showLogo = true}) =>
    AppDarkPageShell(showLogo: showLogo, child: child);

Page<void> _iosPage(GoRouterState state, Widget child, {bool showLogo = true}) {
  return CupertinoPage<void>(
    key: state.pageKey,
    child: _darkPage(child, showLogo: showLogo),
  );
}

Page<void> _tabPage(GoRouterState state, Widget child, int index) {
  TabSlideTransition.registerTab(index);
  return CustomTransitionPage<void>(
    name: 'tab-$index',
    key: state.pageKey,
    child: child,
    transitionDuration: TabSlideTransition.duration,
    reverseTransitionDuration: TabSlideTransition.duration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return TabSlideTransition.build(animation, child);
    },
  );
}

bool _isAuthRoute(String location) {
  return location == RouteNames.login ||
      location == RouteNames.register ||
      location == RouteNames.otp ||
      location == RouteNames.passwordRecovery ||
      location == RouteNames.resetPassword;
}

bool _canEnterApp(Ref ref) {
  final onboardingCompleted = ref.read(onboardingCompletedProvider);
  if (kForceOnboardingForTest) {
    // Test: auth must not skip onboarding; only in-session completion counts.
    return onboardingCompleted;
  }
  final isAuthenticated = ref.read(authSessionProvider).isAuthenticated;
  return onboardingCompleted || isAuthenticated;
}

class RouterRefreshNotifier extends ChangeNotifier {
  RouterRefreshNotifier(this._ref) {
    _ref.listen(onboardingCompletedProvider, (_, __) => notifyListeners());
    _ref.listen(authSessionProvider, (_, __) => notifyListeners());
  }

  final Ref _ref;
}

final routerRefreshNotifierProvider = Provider<RouterRefreshNotifier>((ref) {
  final notifier = RouterRefreshNotifier(ref);
  ref.onDispose(notifier.dispose);
  return notifier;
});

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshListenable = ref.watch(routerRefreshNotifierProvider);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    refreshListenable: refreshListenable,
    initialLocation: kForceOnboardingForTest
        ? RouteNames.onboarding
        : (_canEnterApp(ref) ? RouteNames.home : RouteNames.onboarding),
    onException: (context, state, router) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final toastContext = rootNavigatorKey.currentContext ?? context;
        if (!toastContext.mounted) return;
        AppToast.showSuccess(
          toastContext,
          title: 'common.feature_developing_title'.tr(),
          subtitle: 'common.feature_developing_subtitle'.tr(),
        );
      });
    },
    redirect: (context, state) {
      final location = state.uri.path;
      final canEnterApp = _canEnterApp(ref);

      if (location == RouteNames.root) {
        return canEnterApp ? RouteNames.home : RouteNames.onboarding;
      }

      if (!canEnterApp &&
          location != RouteNames.onboarding &&
          !_isAuthRoute(location)) {
        return RouteNames.onboarding;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: RouteNames.root,
        redirect: (context, state) =>
            kForceOnboardingForTest ? RouteNames.onboarding : RouteNames.home,
      ),
      GoRoute(
        path: RouteNames.onboarding,
        name: 'onboarding',
        pageBuilder: (context, state) =>
            _iosPage(state, const OnboardingScreen()),
      ),
      GoRoute(
        path: RouteNames.login,
        name: 'login',
        pageBuilder: (context, state) =>
            _iosPage(state, const AuthorizationScreen(), showLogo: false),
      ),
      GoRoute(
        path: RouteNames.register,
        name: 'register',
        pageBuilder: (context, state) =>
            _iosPage(state, const RegistrationScreen(), showLogo: false),
      ),
      GoRoute(
        path: RouteNames.otp,
        name: 'otp',
        pageBuilder: (context, state) {
          final extra = state.extra;
          if (extra is AuthOtpPayload) {
            return _iosPage(
              state,
              SmsCodeScreen(
                phone: extra.phone,
                userName: extra.userName,
                flow: extra.flow,
                otpAlreadyRequested: extra.otpAlreadyRequested,
                initialDebugCode: extra.debugCode,
                password: extra.password,
                email: extra.email,
              ),
              showLogo: false,
            );
          }
          final phone = extra as String? ?? '';
          return _iosPage(state, SmsCodeScreen(phone: phone), showLogo: false);
        },
      ),
      GoRoute(
        path: RouteNames.passwordRecovery,
        name: 'passwordRecovery',
        pageBuilder: (context, state) =>
            _iosPage(state, const PasswordRecoveryScreen(), showLogo: false),
      ),
      GoRoute(
        path: RouteNames.resetPassword,
        name: 'resetPassword',
        pageBuilder: (context, state) {
          final extra = state.extra;
          if (extra is ResetPasswordPayload) {
            return _iosPage(
              state,
              ResetPasswordScreen(phone: extra.phone, code: extra.code),
              showLogo: false,
            );
          }

          return _iosPage(
            state,
            const ResetPasswordScreen(phone: '', code: ''),
            showLogo: false,
          );
        },
      ),
      GoRoute(
        path: RouteNames.categories,
        name: 'categories',
        redirect: (context, state) => RouteNames.catalog,
      ),
      GoRoute(
        path: RouteNames.productDetail,
        name: 'productDetail',
        pageBuilder: (context, state) {
          final productId = state.pathParameters['id'] ?? '';
          final extra = state.extra;
          final product = extra is HomeProductItem
              ? extra
              : HomeProductItem(
                  id: productId,
                  title: '',
                  subtitle: '',
                  price: 0,
                  oldPrice: 0,
                  imagePaths: const [],
                  usePlaceholderContent: false,
                );
          return _iosPage(state, ProductDetailSheet(product: product));
        },
      ),
      GoRoute(
        path: RouteNames.filter,
        name: 'filter',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final extra = state.extra;
          if (extra is CategoryFilterArgs) {
            return _iosPage(
              state,
              CategoryFilterScreen(
                initialFilter: extra.initialFilter,
                categorySlug: extra.categorySlug,
                searchQuery: extra.searchQuery,
              ),
            );
          }
          final initialFilter = extra is CategoryFilterState
              ? extra
              : CategoryFilterState.initial;
          return _iosPage(
            state,
            CategoryFilterScreen(initialFilter: initialFilter),
          );
        },
      ),
      GoRoute(
        path: RouteNames.search,
        name: 'search',
        pageBuilder: (context, state) {
          final initialQuery = state.uri.queryParameters['q'] ?? '';
          return _iosPage(state, SearchScreen(initialQuery: initialQuery));
        },
      ),
      GoRoute(
        path: RouteNames.checkout,
        name: 'checkout',
        pageBuilder: (context, state) {
          final extra = state.extra;
          return _iosPage(
            state,
            CheckoutScreen(
              statusCheckout: extra is StatusCheckoutArgs ? extra : null,
            ),
          );
        },
      ),
      GoRoute(
        path: RouteNames.mapPicker,
        name: 'mapPicker',
        pageBuilder: (context, state) {
          final extra = state.extra;
          if (extra is MapPickerPayload) {
            return _iosPage(state, MapPickerScreen.fromPayload(extra));
          }
          return _iosPage(
            state,
            MapPickerScreen(
              initialPoint: SelectedMapLocation.defaultPickupPoint,
            ),
          );
        },
      ),
      GoRoute(
        path: RouteNames.paymentCompleted,
        name: 'paymentCompleted',
        pageBuilder: (context, state) {
          final extra = state.extra;
          final payload = extra is PaymentResultPayload
              ? extra
              : const PaymentResultPayload.failure();
          return _iosPage(state, PaymentCompletedScreen(payload: payload));
        },
      ),
      GoRoute(
        path: RouteNames.orderDetail,
        name: 'orderDetail',
        pageBuilder: (context, state) {
          final orderId = state.pathParameters['id'] ?? '';
          return _iosPage(state, OrderDetailScreen(orderId: orderId));
        },
      ),
      GoRoute(
        path: RouteNames.orderTracking,
        name: 'orderTracking',
        pageBuilder: (context, state) {
          final orderId = state.pathParameters['id'] ?? '';
          return _iosPage(state, OrderTrackingScreen(orderId: orderId));
        },
      ),
      GoRoute(
        path: RouteNames.myData,
        name: 'myData',
        pageBuilder: (context, state) => _iosPage(state, const MyDataScreen()),
      ),
      GoRoute(
        path: RouteNames.myOrders,
        name: 'myOrders',
        pageBuilder: (context, state) =>
            _iosPage(state, const MyOrdersScreen()),
      ),
      GoRoute(
        path: RouteNames.myAddresses,
        name: 'myAddresses',
        pageBuilder: (context, state) =>
            _iosPage(state, const MyAddressesScreen()),
      ),
      GoRoute(
        path: RouteNames.myReviews,
        name: 'myReviews',
        pageBuilder: (context, state) =>
            _iosPage(state, const MyReviewsScreen()),
      ),
      GoRoute(
        path: RouteNames.myPromoCodes,
        name: 'myPromoCodes',
        pageBuilder: (context, state) =>
            _iosPage(state, const MyPromoCodesScreen()),
      ),
      GoRoute(
        path: RouteNames.promoCodeDetail,
        name: 'promoCodeDetail',
        pageBuilder: (context, state) {
          final promoCodeId = state.pathParameters['id'] ?? '';
          return _iosPage(
            state,
            PromoCodeDetailScreen(promoCodeId: promoCodeId),
          );
        },
      ),
      GoRoute(
        path: RouteNames.blog,
        name: 'blog',
        pageBuilder: (context, state) => _iosPage(state, const BlogScreen()),
      ),
      GoRoute(
        path: RouteNames.blogDetail,
        name: 'blogDetail',
        pageBuilder: (context, state) {
          final blogId = state.pathParameters['id'] ?? '';
          return _iosPage(state, BlogDetailScreen(blogId: blogId));
        },
      ),
      GoRoute(
        path: RouteNames.notifications,
        name: 'notifications',
        pageBuilder: (context, state) =>
            _iosPage(state, const NotificationsScreen()),
      ),
      GoRoute(
        path: RouteNames.aboutApp,
        name: 'aboutApp',
        pageBuilder: (context, state) =>
            _iosPage(state, const AboutAppScreen()),
      ),
      GoRoute(
        path: RouteNames.status,
        name: 'status',
        pageBuilder: (context, state) => _iosPage(state, const StatusScreen()),
      ),
      GoRoute(
        path: RouteNames.statusPurchase,
        name: 'statusPurchase',
        pageBuilder: (context, state) {
          final tier = state.extra;
          if (tier is! LoyaltyTier) {
            return _iosPage(state, const StatusScreen());
          }
          return _iosPage(state, StatusPurchaseScreen(tier: tier));
        },
      ),
      GoRoute(
        path: RouteNames.contactUs,
        name: 'contactUs',
        pageBuilder: (context, state) =>
            _iosPage(state, const ContactUsScreen()),
      ),
      GoRoute(
        path: RouteNames.appLanguage,
        name: 'appLanguage',
        pageBuilder: (context, state) =>
            _iosPage(state, const AppLanguageScreen()),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            _darkPage(MainShellScreen(child: child)),
        routes: [
          GoRoute(
            path: RouteNames.home,
            name: 'home',
            pageBuilder: (context, state) =>
                _tabPage(state, const HomeScreen(), 0),
          ),
          GoRoute(
            path: RouteNames.catalog,
            name: 'catalog',
            pageBuilder: (context, state) =>
                _tabPage(state, const CatalogScreen(), 1),
          ),
          GoRoute(
            path: RouteNames.wishlist,
            name: 'wishlist',
            pageBuilder: (context, state) =>
                _tabPage(state, const WishlistScreen(), 2),
          ),
          GoRoute(
            path: RouteNames.cart,
            name: 'cart',
            pageBuilder: (context, state) =>
                _tabPage(state, const CartScreen(), 3),
          ),
          GoRoute(
            path: RouteNames.profile,
            name: 'profile',
            pageBuilder: (context, state) =>
                _tabPage(state, const ProfileScreen(), 4),
          ),
          // Pushed inside the shell so the bottom navigation stays visible.
          GoRoute(
            path: RouteNames.categoryDetail,
            name: 'categoryDetail',
            pageBuilder: (context, state) {
              final categoryId = state.pathParameters['categoryId'] ?? '';
              return _iosPage(
                state,
                CategoryDetailScreen(categoryId: categoryId),
              );
            },
          ),
          GoRoute(
            path: RouteNames.brand,
            name: 'brand',
            pageBuilder: (context, state) {
              final brandId = state.pathParameters['brandId'] ?? '';
              final extra = state.extra;
              return _iosPage(
                state,
                CategoryDetailScreen(
                  categoryId: '',
                  brandRouteId: brandId,
                  brandTitle: extra is String ? extra : null,
                ),
              );
            },
          ),
          GoRoute(
            path: RouteNames.productFeed,
            name: 'productFeed',
            pageBuilder: (context, state) {
              final feedName = state.pathParameters['feed'] ?? '';
              final feed = switch (feedName) {
                'newArrivals' => HomeProductSectionFilter.newArrivals,
                'recommendations' => HomeProductSectionFilter.recommendations,
                'onPromo' => HomeProductSectionFilter.onPromo,
                _ => HomeProductSectionFilter.bestsellers,
              };
              return _iosPage(
                state,
                CategoryDetailScreen(categoryId: '', productFeed: feed),
              );
            },
          ),
        ],
      ),
    ],
  );

  if (kDebugMode) {
    final logger = AppRouteLogger(router);
    ref.onDispose(logger.dispose);
  }

  return router;
});
