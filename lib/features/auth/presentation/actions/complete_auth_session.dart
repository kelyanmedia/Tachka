import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/guest_token_storage.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../cart/presentation/providers/remote_cart_provider.dart';
import '../providers/auth_session_provider.dart';

/// Marks the user authenticated and drops the guest cart token so Dio no
/// longer sends both Bearer + X-Guest-Token.
///
/// Refreshes the cart once while both tokens may still be present (so the
/// backend can merge), then clears the guest token and refreshes again.
/// Guest token is kept if the merge refresh fails so items are not lost.
Future<void> completeAuthenticatedLogin(
  WidgetRef ref, {
  required String? userName,
}) async {
  await applyAuthenticatedSession(
    session: ref.read(authSessionProvider.notifier),
    storage: ref.read(tokenStorageProvider),
    userName: userName,
  );

  var mergeSucceeded = false;
  try {
    await ref.read(remoteCartProvider.notifier).refresh();
    mergeSucceeded = true;
  } catch (_) {}

  if (!mergeSucceeded) {
    // Keep X-Guest-Token so a later cart refresh can still merge.
    return;
  }

  await ref.read(guestTokenStorageProvider).clear();

  try {
    await ref.read(remoteCartProvider.notifier).refresh();
  } catch (_) {}
}

/// Clears guest token on logout so the next guest session starts clean.
Future<void> clearGuestCartToken(WidgetRef ref) async {
  await ref.read(guestTokenStorageProvider).clear();
  ref.invalidate(remoteCartProvider);
}
