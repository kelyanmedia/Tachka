import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/network_connectivity.dart';
import '../../../../core/storage/fresh_install.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../../../push/presentation/providers/push_notifications_provider.dart';
import 'auth_repository_provider.dart';
import 'auth_session_provider.dart';

Future<void> _enterGuest(Ref ref, {required bool completeOnboarding}) async {
  ref.read(authSessionProvider.notifier).state = const AuthSession.guest();
  if (completeOnboarding && !kForceOnboardingForTest) {
    await markOnboardingCompleted(ref);
  }
}

Future<void> _enterAuthenticated(
  Ref ref, {
  required String? userName,
}) async {
  final name = userName?.trim() ?? '';
  ref.read(authSessionProvider.notifier).state = AuthSession.authenticated(
    userName: name.isEmpty ? null : name,
  );
  if (name.isNotEmpty) {
    await ref.read(tokenStorageProvider).writeCachedUserName(name);
  }
  // TEMP TEST: restored auth must not skip onboarding.
  if (!kForceOnboardingForTest) {
    await markOnboardingCompleted(ref);
  }
}

/// Restores session from disk so the router can open without waiting on
/// `GET /v1/auth/me`. Profile refresh runs in [authSessionSyncProvider].
final authSessionRestoreProvider = FutureProvider<void>((ref) async {
  // Leftover iOS Keychain tokens must not skip onboarding on reinstall.
  if (isFreshAppInstallation) {
    return;
  }

  final tokenStorage = ref.read(tokenStorageProvider);
  final tokenFuture = tokenStorage.readAccessToken();
  final nameFuture = tokenStorage.readCachedUserName();
  final onlineFuture = hasNetworkConnection(ref.read(connectivityProvider));

  final token = await tokenFuture;
  final cachedName = await nameFuture;
  final online = await onlineFuture;
  final hasToken = token != null && token.isNotEmpty;

  if (!online) {
    if (hasToken) {
      await _enterAuthenticated(ref, userName: cachedName);
    } else {
      // Do NOT mark onboarding complete — first/offline launch must still
      // show onboarding when the flag is unset in prefs.
      await _enterGuest(ref, completeOnboarding: false);
    }
    return;
  }

  if (!hasToken) {
    return;
  }

  await _enterAuthenticated(ref, userName: cachedName);
});

/// Confirms the restored session in the background after home can render.
final authSessionSyncProvider = FutureProvider<void>((ref) async {
  await ref.watch(authSessionRestoreProvider.future);
  if (ref.read(authSessionProvider).isGuest) return;

  final online = await hasNetworkConnection(ref.read(connectivityProvider));
  if (!online) return;

  final tokenStorage = ref.read(tokenStorageProvider);
  try {
    final user = await ref.read(authRepositoryProvider).getMe();
    await _enterAuthenticated(ref, userName: user.name);
    return;
  } on ApiException catch (error) {
    if (error.statusCode != 401) return;
  } catch (_) {
    return;
  }

  try {
    final response = await ref.read(authRepositoryProvider).refresh();
    await _enterAuthenticated(ref, userName: response.user.name);
  } on ApiException catch (error) {
    if (error.statusCode == 401) {
      await unregisterPushFromBackend(ref);
      await tokenStorage.clear();
      await _enterGuest(ref, completeOnboarding: false);
    }
  } catch (_) {}
});
