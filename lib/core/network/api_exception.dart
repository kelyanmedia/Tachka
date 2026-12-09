import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.errorCode,
    this.fieldErrors = const {},
  });

  final String message;
  final int? statusCode;
  final String? errorCode;
  final Map<String, String> fieldErrors;

  bool get isOtpMismatch => _code == 'otp_mismatch';

  bool get isInvalidCredentials => _code == 'invalid_credentials';

  bool get isTooManyAttempts =>
      statusCode == 429 ||
      _code == 'too_many_attempts' ||
      _code == 'throttle' ||
      message.toLowerCase().contains('too many attempts');

  String get _code => (errorCode ?? '').trim().toLowerCase();

  @override
  String toString() => message;

  static ApiException fromDio(DioException error) {
    final response = error.response;
    final statusCode = response?.statusCode;
    final data = response?.data;

    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final errorCode = _readErrorCode(map);
      final fieldErrors = _readFieldErrors(map);
      if (statusCode == 422) {
        final validationMessage = _readValidationErrors(map);
        if (validationMessage != null && validationMessage.isNotEmpty) {
          return ApiException(
            validationMessage,
            statusCode: statusCode,
            errorCode: errorCode,
            fieldErrors: fieldErrors,
          );
        }
      }

      final message = _readMessage(map);
      if (message != null && message.isNotEmpty) {
        return ApiException(
          message,
          statusCode: statusCode,
          errorCode: errorCode,
          fieldErrors: fieldErrors,
        );
      }

      if (fieldErrors.isNotEmpty) {
        return ApiException(
          fieldErrors.values.first,
          statusCode: statusCode,
          errorCode: errorCode,
          fieldErrors: fieldErrors,
        );
      }
    }

    if (data is String && data.trim().isNotEmpty) {
      return ApiException(data.trim(), statusCode: statusCode);
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException('Connection timeout. Try again.');
      case DioExceptionType.connectionError:
        return ApiException(
          'Cannot reach server at ${error.requestOptions.baseUrl}',
        );
      default:
        break;
    }

    return ApiException(
      error.message ?? 'Request failed',
      statusCode: statusCode,
    );
  }

  static String? _readValidationErrors(Map<String, dynamic> data) {
    final errors = data['errors'];
    if (errors is! Map) return null;

    for (final entry in errors.entries) {
      final value = entry.value;
      if (value is List && value.isNotEmpty) {
        return value.first.toString();
      }
      if (value is String && value.isNotEmpty) {
        return value;
      }
    }

    return null;
  }

  static String? _readErrorCode(Map<String, dynamic> data) {
    final error = data['error'];
    if (error is Map) {
      final code = error['code'];
      if (code is String && code.isNotEmpty) return code;
    }

    final direct = data['code'];
    if (direct is String && direct.isNotEmpty) return direct;
    return null;
  }

  static Map<String, String> _readFieldErrors(Map<String, dynamic> data) {
    final error = data['error'];
    Object? raw;
    if (error is Map) {
      raw = error['details'] ?? error['errors'];
    }
    raw ??= data['errors'] ?? data['details'];
    if (raw is! Map) return const {};

    final result = <String, String>{};
    for (final entry in raw.entries) {
      final key = entry.key.toString();
      final value = entry.value;
      if (value is List && value.isNotEmpty) {
        final text = value.first.toString().trim();
        if (text.isNotEmpty) result[key] = text;
      } else if (value is String && value.trim().isNotEmpty) {
        result[key] = value.trim();
      }
    }
    return result;
  }

  static String? _readMessage(Map<String, dynamic> data) {
    final direct = data['message'];
    if (direct is String && direct.isNotEmpty) return direct;

    final error = data['error'];
    if (error is String && error.isNotEmpty) return error;

    final errors = data['errors'];
    if (errors is Map) {
      for (final entry in errors.entries) {
        final value = entry.value;
        if (value is List && value.isNotEmpty) {
          return value.first.toString();
        }
        if (value is String && value.isNotEmpty) {
          return value;
        }
      }
    }

    return null;
  }
}
