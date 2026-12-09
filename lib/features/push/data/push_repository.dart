import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract final class PushEndpoints {
  static const devices = '/v1/devices';

  static String deviceById(String deviceId) => '$devices/$deviceId';
}

class RegisterDeviceRequest {
  const RegisterDeviceRequest({
    required this.deviceId,
    required this.platform,
    required this.pushToken,
    required this.appVersion,
  });

  final String deviceId;
  final String platform;
  final String pushToken;
  final String appVersion;

  Map<String, dynamic> toJson() {
    return {
      'device_id': deviceId,
      'platform': platform,
      'push_token': pushToken,
      'app_version': appVersion,
    };
  }
}

class RegisterDeviceResult {
  const RegisterDeviceResult({
    required this.deviceId,
    this.message,
  });

  final String deviceId;
  final String? message;

  factory RegisterDeviceResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final fromData = data is Map<String, dynamic> ? _readId(data) : null;
    final deviceId = fromData ?? _readId(json) ?? '';

    return RegisterDeviceResult(
      deviceId: deviceId,
      message: json['message']?.toString(),
    );
  }

  static String? _readId(Map<String, dynamic> json) {
    for (final key in ['id', 'device_id', 'deviceId']) {
      final value = json[key];
      if (value == null) continue;
      final text = value.toString().trim();
      if (text.isNotEmpty) return text;
    }
    return null;
  }
}

class PushApi {
  const PushApi(this._dio);

  final Dio _dio;

  Future<RegisterDeviceResult> registerDevice(
    RegisterDeviceRequest request,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      PushEndpoints.devices,
      data: request.toJson(),
    );

    return RegisterDeviceResult.fromJson(response.data ?? {});
  }

  Future<String> deleteDevice(
    String deviceId, {
    String? bearerToken,
  }) async {
    final response = await _dio.delete<Map<String, dynamic>>(
      PushEndpoints.deviceById(deviceId),
      options: bearerToken == null || bearerToken.trim().isEmpty
          ? null
          : Options(
              extra: {'authorizationBearer': bearerToken.trim()},
            ),
    );

    final message = response.data?['message']?.toString().trim() ?? '';
    return message.isNotEmpty ? message : 'Устройство удалено';
  }
}

const _deviceIdKey = 'push_device_id';
const _fcmTokenKey = 'push_fcm_token';
const _pendingUnregisterTokenKey = 'push_pending_unregister_token';

final deviceIdStorageProvider = Provider<DeviceIdStorage>((ref) {
  return DeviceIdStorage(const FlutterSecureStorage());
});

class DeviceIdStorage {
  const DeviceIdStorage(this._storage);

  final FlutterSecureStorage _storage;

  Future<String?> readDeviceId() => _storage.read(key: _deviceIdKey);

  Future<String?> readFcmToken() => _storage.read(key: _fcmTokenKey);

  Future<String?> readPendingUnregisterToken() =>
      _storage.read(key: _pendingUnregisterTokenKey);

  Future<void> write({
    required String deviceId,
    required String fcmToken,
  }) async {
    await _storage.write(key: _deviceIdKey, value: deviceId);
    await _storage.write(key: _fcmTokenKey, value: fcmToken);
  }

  Future<void> writeDeviceId(String deviceId) {
    return _storage.write(key: _deviceIdKey, value: deviceId);
  }

  Future<void> writePendingUnregisterToken(String token) {
    return _storage.write(key: _pendingUnregisterTokenKey, value: token);
  }

  Future<void> clearPendingUnregisterToken() =>
      _storage.delete(key: _pendingUnregisterTokenKey);

  /// Stable client device id used for register + unregister.
  Future<String> ensureDeviceId() async {
    final existing = await readDeviceId();
    final trimmed = existing?.trim() ?? '';
    if (trimmed.isNotEmpty && trimmed != 'pending') {
      return trimmed;
    }

    final created = _createUuidV4();
    await writeDeviceId(created);
    return created;
  }

  Future<void> clear() async {
    await _storage.delete(key: _deviceIdKey);
    await _storage.delete(key: _fcmTokenKey);
    await _storage.delete(key: _pendingUnregisterTokenKey);
  }

  static String _createUuidV4() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    String hex(int index) => bytes[index].toRadixString(16).padLeft(2, '0');

    return '${hex(0)}${hex(1)}${hex(2)}${hex(3)}-'
        '${hex(4)}${hex(5)}-'
        '${hex(6)}${hex(7)}-'
        '${hex(8)}${hex(9)}-'
        '${hex(10)}${hex(11)}${hex(12)}${hex(13)}${hex(14)}${hex(15)}';
  }
}

class PushRepository {
  const PushRepository(this._api, this._deviceIdStorage);

  final PushApi _api;
  final DeviceIdStorage _deviceIdStorage;

  Future<String?> registerToken({
    required String token,
    required String platform,
    required String appVersion,
  }) async {
    final deviceId = await _deviceIdStorage.ensureDeviceId();

    final result = await _api.registerDevice(
      RegisterDeviceRequest(
        deviceId: deviceId,
        platform: platform,
        pushToken: token,
        appVersion: appVersion,
      ),
    );

    // Prefer backend id when returned; otherwise keep the client id we sent.
    final backendId = result.deviceId.trim();
    final resolvedId = backendId.isNotEmpty ? backendId : deviceId;
    await _deviceIdStorage.write(deviceId: resolvedId, fcmToken: token);
    // New authenticated registration supersedes any pending logout DELETE.
    await _deviceIdStorage.clearPendingUnregisterToken();

    if (kDebugMode) {
      debugPrint(
        'Device registered on backend OK id=$resolvedId message=${result.message}',
      );
    }
    return resolvedId;
  }

  /// Deletes the device on the backend while auth is still valid.
  /// Local storage is cleared only after a successful delete (or if there
  /// was nothing to delete). Failed deletes keep the id + optional bearer
  /// for a later retry (offline logout).
  Future<bool> unregisterDevice({String? bearerToken}) async {
    final deviceId = await _deviceIdStorage.readDeviceId();
    final pendingToken =
        (await _deviceIdStorage.readPendingUnregisterToken())?.trim();
    final authToken = (bearerToken ?? pendingToken)?.trim();

    if (deviceId == null || deviceId.isEmpty || deviceId == 'pending') {
      await _deviceIdStorage.clear();
      if (kDebugMode) {
        debugPrint('Push unregister skipped: no stored device id');
      }
      return true;
    }

    try {
      final message = await _api.deleteDevice(
        deviceId,
        bearerToken: authToken,
      );
      await _deviceIdStorage.clear();
      if (kDebugMode) {
        debugPrint('Device unregistered on backend OK: $message');
      }
      return true;
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      // Already gone / unauthorized device — treat as cleaned up locally.
      if (status == 404 || status == 401 || status == 403) {
        await _deviceIdStorage.clear();
        if (kDebugMode) {
          debugPrint('Push unregister treated as done (HTTP $status)');
        }
        return true;
      }
      await _rememberPendingUnregister(authToken);
      if (kDebugMode) {
        debugPrint('Push device unregister failed: $error');
      }
      return false;
    } catch (error) {
      await _rememberPendingUnregister(authToken);
      if (kDebugMode) {
        debugPrint('Push device unregister failed: $error');
      }
      return false;
    }
  }

  Future<void> _rememberPendingUnregister(String? authToken) async {
    final token = authToken?.trim() ?? '';
    if (token.isEmpty) return;
    await _deviceIdStorage.writePendingUnregisterToken(token);
    if (kDebugMode) {
      debugPrint('Push unregister pending; will retry when online');
    }
  }

  /// True when a failed logout left a device that still needs DELETE.
  Future<bool> hasPendingUnregister() async {
    final deviceId = await _deviceIdStorage.readDeviceId();
    final pending =
        (await _deviceIdStorage.readPendingUnregisterToken())?.trim() ?? '';
    final hasDevice =
        deviceId != null && deviceId.isNotEmpty && deviceId != 'pending';
    return hasDevice && pending.isNotEmpty;
  }

  /// Clears local push ids without calling the API (token already gone).
  Future<void> clearLocalDevice() => _deviceIdStorage.clear();
}
