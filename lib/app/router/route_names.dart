class RouteNames {
  // Root
  static const String root = '/';

  // Auth
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String otp = '/otp';
  static const String passwordRecovery = '/password-recovery';
  static const String resetPassword = '/reset-password';

  // Main tabs
  static const String home = '/home';
  static const String catalog = '/catalog';
  static const String cart = '/cart';
  static const String profile = '/profile';

  // Profile & account
  static const String myData = '/my-data';
  static const String myOrders = '/my-orders';
  static const String myAddresses = '/my-addresses';
  static const String myReviews = '/my-reviews';
  static const String myPromoCodes = '/my-promo-codes';
  static const String promoCodeDetail = '/promo-code/:id';
  static const String notifications = '/notifications';
  static const String aboutApp = '/about-app';
  static const String contactUs = '/contact-us';
  static const String appLanguage = '/app-language';
  static const String status = '/status';
  static const String statusPurchase = '/status/purchase';

  // Blog
  static const String blog = '/blog';
  static const String blogDetail = '/blog/:id';

  // Commerce
  static const String wishlist = '/wishlist';
  static const String checkout = '/checkout';
  static const String mapPicker = '/map-picker';
  static const String paymentCompleted = '/payment-completed';
  static const String orderDetail = '/order/:id';
  static const String orderTracking = '/order-tracking/:id';

  // Catalog
  static const String categories = '/categories';
  static const String categoryDetail = '/category/:categoryId';
  static const String brand = '/brand/:brandId';
  static const String productFeed = '/feed/:feed';
  static const String filter = '/filter';
  static const String search = '/search';
  static const String productDetail = '/product/:id';

  // Helpers
  static String promoCodeDetailPath(String id) => '/promo-code/$id';

  static String blogDetailPath(String id) => '/blog/$id';
  static String orderDetailPath(String id) => '/order/$id';
  static String orderTrackingPath(String id) => '/order-tracking/$id';

  static String categoryDetailPath(String categoryId) =>
      '/category/$categoryId';

  static String brandPath(String brandId) =>
      '/brand/${Uri.encodeComponent(brandId)}';

  static String productFeedPath(String feed) => '/feed/$feed';

  static String productDetailPath(String id) =>
      '/product/${Uri.encodeComponent(id)}';
}
