import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/network/api_exception.dart';
import '../../../notifications/providers/notifications_provider.dart';
import '../../../push/presentation/providers/push_notifications_provider.dart';
import '../../../wishlist/presentation/providers/wishlist_provider.dart';
import '../providers/auth_repository_provider.dart';
import '../providers/auth_session_provider.dart';
import 'complete_auth_session.dart';
import '../../../profile/presentation/providers/orders_provider.dart';
import '../../../profile/presentation/providers/promo_codes_provider.dart';
import '../../../profile/presentation/providers/user_profile_provider.dart';
import '../../../profile/presentation/providers/user_reviews_provider.dart';

/// Clears local user-scoped state and returns the UI to the login screen.
Future<void> clearSessionAndGoToLogin(
  BuildContext context,
  WidgetRef ref,
) async {
  if (!context.mounted) return;

  clearUserProfileOverride(ref);
  ref.invalidate(remoteUserProfileProvider);
  ref.read(wishlistOverridesProvider.notifier).state = null;
  ref.invalidate(favoritesProvider);
  ref.invalidate(ordersProvider);
  ref.invalidate(notificationsProvider);
  ref.invalidate(unreadNotificationsCountProvider);
  ref.invalidate(promoCodesProvider);
  ref.invalidate(userReviewsProvider);
  await clearGuestCartToken(ref);
  ref.read(authSessionProvider.notifier).state = const AuthSession.guest();

  if (!context.mounted) return;
  context.go(RouteNames.login);
}

Future<void> performLogout(
  BuildContext context,
  WidgetRef ref, {
  void Function(String message)? onError,
}) async {
  await unregisterPushFromWidgetRef(ref);

  try {
    await ref.read(authRepositoryProvider).logout();
  } on ApiException catch (error) {
    onError?.call(error.message);
  }

  if (!context.mounted) return;
  await clearSessionAndGoToLogin(context, ref);
}

Future<void> performDeleteAccount(
  BuildContext context,
  WidgetRef ref, {
  void Function(String message)? onError,
}) async {
  // Same local session teardown as logout; delete-account copy stays in the UI.
  await unregisterPushFromWidgetRef(ref);

  try {
    await ref.read(authRepositoryProvider).deleteAccount();
  } on ApiException catch (error) {
    onError?.call(error.message);
  }

  if (!context.mounted) return;
  await clearSessionAndGoToLogin(context, ref);
}
