import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../config/app_config.dart';
import '../localization/app_locale_code_provider.dart';
import '../storage/guest_token_storage.dart';
import '../storage/token_storage.dart';
import 'auth_refresh_interceptor.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final localeCode = ref.read(appLocaleCodeProvider).trim();
        if (localeCode.isNotEmpty) {
          options.headers['Accept-Language'] = localeCode;
        }

        // Allow one-off authenticated calls after logout (e.g. pending
        // push-device unregister) without restoring the session token.
        final bearerOverride = options.extra['authorizationBearer'];
        if (bearerOverride is String && bearerOverride.trim().isNotEmpty) {
          options.headers['Authorization'] = 'Bearer ${bearerOverride.trim()}';
        } else {
          final token = await ref.read(tokenStorageProvider).readAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        }

        final guestToken =
            await ref.read(guestTokenStorageProvider).readGuestToken();
        if (guestToken != null && guestToken.isNotEmpty) {
          options.headers['X-Guest-Token'] = guestToken;
        }

        handler.next(options);
      },
    ),
  );

  dio.interceptors.add(authRefreshInterceptor(ref, dio));

  if (kDebugMode) {
    dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        error: true,
        compact: true,
      ),
    );
  }

  return dio;
});
