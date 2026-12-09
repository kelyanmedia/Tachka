import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/data/auth_api.dart';
import '../../features/auth/data/models/register_response.dart';
import '../../features/auth/presentation/providers/auth_session_provider.dart';
import '../../features/push/data/push_repository.dart';
import '../config/app_config.dart';
import '../storage/token_storage.dart';

Completer<bool>? _refreshInFlight;

bool _shouldSkipAuthRefresh(RequestOptions options) {
  if (options.extra['skipAuthRefresh'] == true) return true;

  final path = options.path.toLowerCase();
  const skipFragments = <String>[
    '/v1/auth/login',
    '/v1/auth/register',
    '/v1/auth/refresh',
    '/v1/auth/logout',
    '/v1/auth/account',
    '/v1/auth/otp',
    '/v1/auth/forgot',
    '/v1/auth/reset',
    '/v1/auth/password',
  ];
  return skipFragments.any(path.contains);
}

/// Refreshes the access token with a bare Dio client (no interceptors)
/// to avoid 401 → refresh → 401 loops.
Future<bool> refreshAccessToken(TokenStorage storage) async {
  if (_refreshInFlight != null) {
    return _refreshInFlight!.future;
  }

  final completer = Completer<bool>();
  _refreshInFlight = completer;

  try {
    final current = (await storage.readAccessToken())?.trim() ?? '';
    if (current.isEmpty) {
      completer.complete(false);
      return false;
    }

    final dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 20),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $current',
        },
      ),
    );

    final response = await dio.post<Map<String, dynamic>>(AuthEndpoints.refresh);
    final parsed = RegisterResponse.fromJson(response.data ?? {});
    final next = parsed.token.trim();
    if (next.isEmpty) {
      completer.complete(false);
      return false;
    }

    await storage.writeAccessToken(next);
    completer.complete(true);
    return true;
  } catch (error) {
    if (kDebugMode) {
      debugPrint('Access token refresh failed: $error');
    }
    completer.complete(false);
    return false;
  } finally {
    if (identical(_refreshInFlight, completer)) {
      _refreshInFlight = null;
    }
  }
}

Future<void> forceGuestAfterAuthFailure(Ref ref) async {
  final storage = ref.read(tokenStorageProvider);
  final accessToken = (await storage.readAccessToken())?.trim() ?? '';
  final deviceStorage = ref.read(deviceIdStorageProvider);

  if (accessToken.isNotEmpty) {
    final deviceId = await deviceStorage.readDeviceId();
    final hasDevice =
        deviceId != null && deviceId.isNotEmpty && deviceId != 'pending';
    if (hasDevice) {
      await deviceStorage.writePendingUnregisterToken(accessToken);
    }
  }

  await storage.clear();
  ref.read(authSessionProvider.notifier).state = const AuthSession.guest();
}

Interceptor authRefreshInterceptor(Ref ref, Dio dio) {
  return InterceptorsWrapper(
    onError: (error, handler) async {
      if (error.response?.statusCode != 401) {
        return handler.next(error);
      }
      if (_shouldSkipAuthRefresh(error.requestOptions)) {
        return handler.next(error);
      }

      final storage = ref.read(tokenStorageProvider);
      final hadToken =
          ((await storage.readAccessToken())?.trim() ?? '').isNotEmpty;
      if (!hadToken) {
        return handler.next(error);
      }

      final refreshed = await refreshAccessToken(storage);
      if (!refreshed) {
        await forceGuestAfterAuthFailure(ref);
        return handler.next(error);
      }

      try {
        final request = error.requestOptions;
        final newToken = (await storage.readAccessToken())?.trim() ?? '';
        if (newToken.isNotEmpty) {
          request.headers['Authorization'] = 'Bearer $newToken';
        }
        request.extra['skipAuthRefresh'] = true;
        final response = await dio.fetch<dynamic>(request);
        return handler.resolve(response);
      } catch (retryError) {
        if (retryError is DioException) {
          return handler.next(retryError);
        }
        return handler.next(error);
      }
    },
  );
}
