import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../core/firebase/firebase_bootstrap.dart';
import '../../../../core/firebase/push_notification_service.dart';
import '../../../../core/network/dio_provider.dart';
import '../../../../core/network/network_connectivity.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../data/push_repository.dart';

final pushApiProvider = Provider<PushApi>((ref) {
  return PushApi(ref.watch(dioProvider));
});

final pushRepositoryProvider = Provider<PushRepository>((ref) {
  return PushRepository(
    ref.watch(pushApiProvider),
    ref.watch(deviceIdStorageProvider),
  );
});

/// Last FCM token successfully posted to the backend (in-memory).
String? _lastRegisteredToken;
Future<void>? _registerInFlight;
bool _unregisterInFlight = false;

final pushNotificationsBootstrapProvider = Provider<void>((ref) {
  // Keep setup alive for the app lifetime.
  ref.listen<AsyncValue<void>>(
    pushNotificationsSetupProvider,
    (_, _) {},
  );

  ref.listen<AuthSession>(
    authSessionProvider,
    (previous, next) {
      if (previous?.isAuthenticated == next.isAuthenticated) {
        return;
      }

      if (next.isAuthenticated) {
        unawaited(syncPushTokenToBackend(ref));
        return;
      }

      // Becoming guest: unregister only while the access token is still valid.
      // Explicit logout paths call [unregisterPushFromBackend] before clearing
      // the token; this covers other guest transitions.
      unawaited(_handleBecameGuest(ref));
    },
  );

  final connectivitySub =
      ref.read(connectivityProvider).onConnectivityChanged.listen((results) {
    final online = results.any((r) => r != ConnectivityResult.none);
    if (!online) return;
    if (ref.read(authSessionProvider).isAuthenticated) {
      unawaited(syncPushTokenToBackend(ref));
    } else {
      unawaited(retryPendingPushUnregister(ref));
    }
  });

  final lifecycle = AppLifecycleListener(
    onResume: () {
      unawaited(_debugLogCurrentFcmToken());
      if (ref.read(authSessionProvider).isAuthenticated) {
        unawaited(syncPushTokenToBackend(ref));
        unawaited(PushNotificationService.instance.requestPermission());
      } else {
        unawaited(retryPendingPushUnregister(ref));
      }
    },
  );

  ref.onDispose(() {
    unawaited(connectivitySub.cancel());
    lifecycle.dispose();
  });
});

final pushNotificationsSetupProvider = FutureProvider<void>((ref) async {
  if (kIsWeb) {
    return;
  }

  await FirebaseBootstrap.initialize();
  if (!FirebaseBootstrap.isReady) {
    if (kDebugMode) {
      debugPrint('Push setup skipped: Firebase not ready');
    }
    return;
  }

  try {
    final service = PushNotificationService.instance;
    await service.initialize();
    await service.requestPermission();

    final tokenSub = service.onTokenRefresh.listen((token) {
      _debugLogFcmToken(token);
      unawaited(_registerToken(ref, token));
    });
    ref.onDispose(() {
      unawaited(tokenSub.cancel());
    });

    final token = await service.getTokenWithRetry();
    if (token != null && token.isNotEmpty) {
      _debugLogFcmToken(token);
      if (ref.read(authSessionProvider).isAuthenticated) {
        await _registerToken(ref, token);
      }
    } else if (kDebugMode) {
      debugPrint('FCM device token is null (check APNs / permission)');
    }
  } catch (error, stackTrace) {
    if (kDebugMode) {
      debugPrint('Push setup skipped: $error');
      debugPrint('$stackTrace');
    }
  }
});

/// Call this **before** clearing the access token (logout / forced session end).
Future<void> unregisterPushFromBackend(Ref ref) async {
  _lastRegisteredToken = null;
  if (_unregisterInFlight) return;
  _unregisterInFlight = true;
  try {
    final accessToken =
        await ref.read(tokenStorageProvider).readAccessToken();
    await ref.read(pushRepositoryProvider).unregisterDevice(
          bearerToken: accessToken,
        );
  } finally {
    _unregisterInFlight = false;
  }
}

/// UI logout helper — call before [AuthRepository.logout].
Future<void> unregisterPushFromWidgetRef(WidgetRef ref) async {
  _lastRegisteredToken = null;
  if (_unregisterInFlight) return;
  _unregisterInFlight = true;
  try {
    final accessToken =
        await ref.read(tokenStorageProvider).readAccessToken();
    await ref.read(pushRepositoryProvider).unregisterDevice(
          bearerToken: accessToken,
        );
  } finally {
    _unregisterInFlight = false;
  }
}

/// Retries DELETE /v1/devices after an offline logout once network returns.
Future<void> retryPendingPushUnregister(Ref ref) async {
  final repo = ref.read(pushRepositoryProvider);
  if (!await repo.hasPendingUnregister()) return;

  final online = await hasNetworkConnection(ref.read(connectivityProvider));
  if (!online) return;

  if (_unregisterInFlight) return;
  _unregisterInFlight = true;
  try {
    final ok = await repo.unregisterDevice();
    if (kDebugMode) {
      debugPrint(
        ok
            ? 'Pending push unregister completed'
            : 'Pending push unregister still failing',
      );
    }
  } finally {
    _unregisterInFlight = false;
  }
}

Future<void> syncPushTokenToBackend(Ref ref) async {
  if (kIsWeb) {
    return;
  }
  await FirebaseBootstrap.initialize();
  if (!FirebaseBootstrap.isReady) {
    return;
  }
  if (!ref.read(authSessionProvider).isAuthenticated) {
    return;
  }

  final online = await hasNetworkConnection(ref.read(connectivityProvider));
  if (!online) {
    if (kDebugMode) {
      debugPrint('Push sync deferred: offline');
    }
    return;
  }

  final token =
      await PushNotificationService.instance.getTokenWithRetry();
  if (token == null || token.isEmpty) {
    if (kDebugMode) {
      debugPrint('Push sync skipped: no FCM token yet');
    }
    return;
  }

  _debugLogFcmToken(token);
  await _registerToken(ref, token);
}

Future<void> _handleBecameGuest(Ref ref) async {
  _lastRegisteredToken = null;

  final accessToken =
      await ref.read(tokenStorageProvider).readAccessToken();
  if (accessToken != null && accessToken.isNotEmpty) {
    await ref.read(pushRepositoryProvider).unregisterDevice(
          bearerToken: accessToken,
        );
    return;
  }

  final repo = ref.read(pushRepositoryProvider);
  // Offline logout may have left a pending DELETE — keep local ids so we
  // can retry with the saved bearer when connectivity returns.
  if (await repo.hasPendingUnregister()) {
    if (kDebugMode) {
      debugPrint('Push device kept for pending unregister retry');
    }
    unawaited(retryPendingPushUnregister(ref));
    return;
  }

  await repo.clearLocalDevice();
  if (kDebugMode) {
    debugPrint('Push local device cleared after guest transition');
  }
}

Future<void> _registerToken(Ref ref, String token) async {
  if (!ref.read(authSessionProvider).isAuthenticated) {
    return;
  }
  if (token.isEmpty) {
    return;
  }

  // Deduplicate while a register is already running.
  if (_registerInFlight != null) {
    await _registerInFlight;
    if (_lastRegisteredToken == token) {
      return;
    }
  }

  // Same token already synced this session — skip redundant sync triggers
  // (onResume, connectivity restored, auth listener, etc.).
  if (_lastRegisteredToken == token) {
    return;
  }

  // After app restart: skip POST if the persisted token is unchanged.
  final stored = await ref.read(deviceIdStorageProvider).readFcmToken();
  if (stored == token) {
    _lastRegisteredToken = token;
    return;
  }

  final future = _registerTokenWithRetry(ref, token);
  _registerInFlight = future;
  try {
    await future;
  } finally {
    if (identical(_registerInFlight, future)) {
      _registerInFlight = null;
    }
  }
}

Future<void> _registerTokenWithRetry(Ref ref, String token) async {
  const maxAttempts = 4;

  for (var attempt = 0; attempt < maxAttempts; attempt++) {
    if (!ref.read(authSessionProvider).isAuthenticated) {
      return;
    }

    final online = await hasNetworkConnection(ref.read(connectivityProvider));
    if (!online) {
      if (kDebugMode) {
        debugPrint('Push register wait: offline (attempt ${attempt + 1})');
      }
      await Future<void>.delayed(Duration(seconds: 1 << attempt));
      continue;
    }

    if (kDebugMode) {
      debugPrint(
        'POST /v1/devices platform=${_platformName()} '
        'push_token=${_redactToken(token)} attempt=${attempt + 1}',
      );
    }

    try {
      final appVersion = await _resolveAppVersion();
      await ref.read(pushRepositoryProvider).registerToken(
            token: token,
            platform: _platformName(),
            appVersion: appVersion,
          );
      _lastRegisteredToken = token;
      return;
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Device token backend sync error: $error');
      }
      if (attempt < maxAttempts - 1) {
        await Future<void>.delayed(Duration(seconds: 1 << attempt));
      }
    }
  }
}

String? _cachedAppVersion;

Future<String> _resolveAppVersion() async {
  final cached = _cachedAppVersion;
  if (cached != null && cached.isNotEmpty) {
    return cached;
  }

  try {
    final info = await PackageInfo.fromPlatform();
    final version = info.version.trim();
    final build = info.buildNumber.trim();
    final resolved = build.isEmpty ? version : '$version+$build';
    _cachedAppVersion = resolved.isEmpty ? '1.0.0' : resolved;
  } catch (_) {
    _cachedAppVersion = '1.0.0';
  }

  return _cachedAppVersion!;
}

String _platformName() {
  if (kIsWeb) {
    return 'web';
  }
  if (Platform.isIOS) {
    return 'ios';
  }
  if (Platform.isAndroid) {
    return 'android';
  }
  return defaultTargetPlatform.name;
}

String _redactToken(String token) {
  if (token.length <= 12) return '***';
  return '${token.substring(0, 6)}…${token.substring(token.length - 4)}';
}

void _debugLogFcmToken(String token) {
  if (!kDebugMode || token.isEmpty) {
    return;
  }
  debugPrint('');
  debugPrint(
    '╔══════════════════════════════════════════════════════════════╗',
  );
  debugPrint(
    '║  FCM TOKEN (copy for Firebase Console → Send test message) ║',
  );
  debugPrint(
    '╠══════════════════════════════════════════════════════════════╣',
  );
  debugPrint('║  $token');
  debugPrint(
    '╚══════════════════════════════════════════════════════════════╝',
  );
  debugPrint('');
}

Future<void> _debugLogCurrentFcmToken() async {
  if (!kDebugMode || kIsWeb || !FirebaseBootstrap.isReady) {
    return;
  }
  try {
    final token = await PushNotificationService.instance.getToken();
    if (token != null && token.isNotEmpty) {
      _debugLogFcmToken(token);
    }
  } catch (_) {}
}
