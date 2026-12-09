import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../notifications/providers/notifications_provider.dart';
import '../../../profile/presentation/providers/orders_provider.dart';
import '../../../profile/presentation/providers/promo_codes_provider.dart';
import '../../../profile/presentation/providers/user_profile_provider.dart';
import '../../../profile/presentation/providers/user_reviews_provider.dart';
import '../../../wishlist/presentation/providers/wishlist_provider.dart';
import 'auth_session_provider.dart';

/// Clears user-scoped caches whenever the session becomes guest
/// (explicit logout or forced 401 logout).
final authSessionCleanupProvider = Provider<void>((ref) {
  ref.listen<AuthSession>(authSessionProvider, (previous, next) {
    if (previous?.isAuthenticated != true || next.isAuthenticated) {
      return;
    }

    ref.read(userProfileOverrideProvider.notifier).state = null;
    ref.read(wishlistOverridesProvider.notifier).state = null;
    ref.invalidate(remoteUserProfileProvider);
    ref.invalidate(favoritesProvider);
    ref.invalidate(ordersProvider);
    ref.invalidate(notificationsProvider);
    ref.invalidate(unreadNotificationsCountProvider);
    ref.invalidate(promoCodesProvider);
    ref.invalidate(userReviewsProvider);
  });
});
