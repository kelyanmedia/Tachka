import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_navigator.dart';
import '../../app/router/route_names.dart';
import '../../features/home/presentation/models/home_models.dart';
import '../../features/home/presentation/widgets/product_detail_sheet.dart';

/// Resolves and opens routes from FCM / local-notification payloads.
/// Only known in-app paths are allowed (no open redirects).
abstract final class PushNotificationRouter {
  static const _routeKey = 'route';
  static const _pathKey = 'path';
  static const _orderIdKey = 'order_id';
  static const _typeKey = 'type';
  static const _productSlugKey = 'product_slug';
  static const _productIdKey = 'product_id';
  static const _slugKey = 'slug';

  static final _productPathPattern = RegExp(r'^/products?/([^/]+)$');

  static const _exactRoutes = <String>{
    RouteNames.home,
    RouteNames.catalog,
    RouteNames.wishlist,
    RouteNames.profile,
    RouteNames.myData,
    RouteNames.myOrders,
    RouteNames.myAddresses,
    RouteNames.myReviews,
    RouteNames.myPromoCodes,
    RouteNames.notifications,
    RouteNames.aboutApp,
    RouteNames.contactUs,
    RouteNames.appLanguage,
    RouteNames.blog,
    RouteNames.cart,
    RouteNames.checkout,
    RouteNames.paymentCompleted,
    RouteNames.categories,
    RouteNames.filter,
    RouteNames.search,
    RouteNames.status,
  };

  static final _patternRoutes = <RegExp>[
    RegExp(r'^/order/[^/]+$'),
    RegExp(r'^/blog/[^/]+$'),
    RegExp(r'^/promo-code/[^/]+$'),
    RegExp(r'^/category/[^/]+$'),
    RegExp(r'^/product/[^/]+$'),
    RegExp(r'^/products/[^/]+$'),
  ];

  static String? routeFromData(Map<String, dynamic> data) {
    final directRoute =
        _readString(data[_routeKey]) ?? _readString(data[_pathKey]);
    if (directRoute != null) {
      return sanitizeRoute(directRoute);
    }

    final orderId = _readString(data[_orderIdKey]);
    if (orderId != null) {
      return sanitizeRoute(RouteNames.orderDetailPath(orderId));
    }

    final type = _readString(data[_typeKey]);
    final mapped = switch (type) {
      'order' || 'order_status' => RouteNames.myOrders,
      'promotion' || 'promo' => RouteNames.myPromoCodes,
      'notification' || 'notifications' => RouteNames.notifications,
      'cart' => RouteNames.cart,
      'home' => RouteNames.home,
      'catalog' || 'category' => RouteNames.catalog,
      'wishlist' || 'favorites' => RouteNames.wishlist,
      'profile' => RouteNames.profile,
      'product' || 'products' => RouteNames.catalog,
      'blog' => RouteNames.blog,
      'search' => RouteNames.search,
      'status' || 'loyalty' => RouteNames.status,
      _ => RouteNames.notifications,
    };
    return sanitizeRoute(mapped);
  }

  static void openFromData(Map<String, dynamic> data) {
    final productRef = productRefFromData(data);
    if (productRef != null) {
      openProductSheet(productRef);
      return;
    }

    final route = routeFromData(data) ?? RouteNames.notifications;
    openRoute(route);
  }

  static void openFromPayload(String payload) {
    final productRef = productRefFromPath(payload);
    if (productRef != null) {
      openProductSheet(productRef);
      return;
    }

    final route = sanitizeRoute(payload) ?? RouteNames.notifications;
    openRoute(route);
  }

  /// Product slug or id from push payload fields / path.
  static String? productRefFromData(Map<String, dynamic> data) {
    final fromFields = _readString(data[_productSlugKey]) ??
        _readString(data[_slugKey]) ??
        _readString(data[_productIdKey]);
    if (fromFields != null) return fromFields;

    final path =
        _readString(data[_routeKey]) ?? _readString(data[_pathKey]);
    return productRefFromPath(path);
  }

  static String? productRefFromPath(String? raw) {
    if (raw == null) return null;
    var route = raw.trim();
    if (route.isEmpty) return null;
    if (!route.startsWith('/')) route = '/$route';

    final uri = Uri.tryParse(route);
    if (uri == null) return null;

    final match = _productPathPattern.firstMatch(uri.path);
    if (match == null) return null;
    return Uri.decodeComponent(match.group(1)!).trim();
  }

  static void openProductSheet(String productRef) {
    final trimmed = productRef.trim();
    if (trimmed.isEmpty) {
      openRoute(RouteNames.catalog);
      return;
    }
    _openProductWithRetry(trimmed, attemptsLeft: 15);
  }

  static void openRoute(String route) {
    _openRouteWithRetry(route, attemptsLeft: 15);
  }

  static void _openProductWithRetry(
    String productRef, {
    required int attemptsLeft,
  }) {
    final context = rootNavigatorKey.currentContext;
    if (context != null) {
      try {
        ProductDetailSheet.show(
          HomeProductItem(
            id: productRef,
            title: '',
            subtitle: '',
            price: 0,
            oldPrice: 0,
            imagePaths: const [],
            usePlaceholderContent: false,
          ),
        );
        return;
      } catch (error) {
        if (kDebugMode) {
          debugPrint('Push product page failed: $error');
        }
      }
    } else if (kDebugMode && attemptsLeft == 15) {
      debugPrint('Push product waiting for navigator: $productRef');
    }

    if (attemptsLeft <= 0) {
      // Last resort: search by slug/id.
      openRoute(_searchRouteForProduct(productRef));
      return;
    }

    Future<void>.delayed(const Duration(milliseconds: 200), () {
      _openProductWithRetry(productRef, attemptsLeft: attemptsLeft - 1);
    });
  }

  static void _openRouteWithRetry(String route, {required int attemptsLeft}) {
    final normalizedRoute = route.startsWith('/') ? route : '/$route';
    final context = rootNavigatorKey.currentContext;

    if (context != null) {
      try {
        GoRouter.of(context).push(normalizedRoute);
        return;
      } catch (error) {
        if (kDebugMode) {
          debugPrint('Push route push failed: $error');
        }
        // Fall through to retry / give up.
      }
    } else if (kDebugMode && attemptsLeft == 15) {
      debugPrint('Push route waiting for navigator: $normalizedRoute');
    }

    if (attemptsLeft <= 0) {
      if (kDebugMode) {
        debugPrint('Push route skipped, navigator never ready: $normalizedRoute');
      }
      return;
    }

    Future<void>.delayed(const Duration(milliseconds: 200), () {
      _openRouteWithRetry(normalizedRoute, attemptsLeft: attemptsLeft - 1);
    });
  }

  /// Returns a safe in-app path, or null if the value is not allowed.
  static String? sanitizeRoute(String? raw) {
    if (raw == null) return null;

    var route = raw.trim();
    if (route.isEmpty) return null;

    // Block absolute URLs / schemes.
    final lower = route.toLowerCase();
    if (lower.contains('://') ||
        lower.startsWith('javascript:') ||
        lower.startsWith('data:') ||
        lower.contains('..')) {
      if (kDebugMode) {
        debugPrint('Push route rejected (unsafe): $raw');
      }
      return null;
    }

    if (!route.startsWith('/')) {
      route = '/$route';
    }

    final uri = Uri.tryParse(route);
    if (uri == null || uri.path.isEmpty) {
      return null;
    }

    final pathOnly = uri.path;
    final query = uri.hasQuery ? '?${uri.query}' : '';

    // Product paths are opened as the product detail page.
    if (_productPathPattern.hasMatch(pathOnly)) {
      return null;
    }

    if (_exactRoutes.contains(pathOnly)) {
      // Preserve query for screens that use it (e.g. /search?q=...).
      if (pathOnly == RouteNames.search && query.isNotEmpty) {
        final q = uri.queryParameters['q']?.trim();
        if (q != null && q.isNotEmpty) {
          return '${RouteNames.search}?q=${Uri.encodeQueryComponent(q)}';
        }
      }
      return pathOnly;
    }

    for (final pattern in _patternRoutes) {
      if (pattern.hasMatch(pathOnly)) {
        return pathOnly;
      }
    }

    if (kDebugMode) {
      debugPrint('Push route rejected (not allow-listed): $raw');
    }
    return null;
  }

  static String _searchRouteForProduct(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return RouteNames.catalog;
    return '${RouteNames.search}?q=${Uri.encodeQueryComponent(trimmed)}';
  }

  static String? _readString(dynamic value) {
    if (value == null) {
      return null;
    }

    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }
}
