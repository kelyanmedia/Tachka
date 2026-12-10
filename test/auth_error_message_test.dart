import 'package:carpro_uz/core/network/api_exception.dart';
import 'package:carpro_uz/features/auth/presentation/utils/auth_error_message.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

ApiException from(int status, Map<String, dynamic> data) {
  return ApiException.fromDio(
    DioException(
      requestOptions: RequestOptions(path: '/v1/auth/login'),
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: RequestOptions(path: '/v1/auth/login'),
        statusCode: status,
        data: data,
      ),
    ),
  );
}

void main() {
  test('classifies login invalid_credentials', () {
    final error = from(422, {
      'message': 'Неверный логин или пароль',
      'error': {'code': 'invalid_credentials', 'type': 'authentication'},
    });
    expect(classifyAuthError(error), AuthErrorKind.invalidCredentials);
  });

  test('classifies already registered phone', () {
    final error = from(422, {
      'message': 'Этот номер уже зарегистрирован',
      'error': {
        'code': 'validation',
        'details': {
          'phone': ['Этот номер уже зарегистрирован'],
        },
      },
    });
    expect(classifyAuthError(error), AuthErrorKind.phoneTaken);
  });

  test('classifies otp mismatch', () {
    final error = from(422, {
      'message': 'Неверный или истёкший код',
      'error': {'code': 'otp_mismatch'},
    });
    expect(classifyAuthError(error), AuthErrorKind.otpMismatch);
  });

  test('classifies 429 throttle', () {
    final error = from(429, {'message': 'Too Many Attempts.'});
    expect(classifyAuthError(error), AuthErrorKind.tooManyAttempts);
  });

  test('classifies phone not verified', () {
    final error = from(403, {
      'message': 'Номер не подтверждён',
      'error': {'code': 'phone_not_verified'},
    });
    expect(classifyAuthError(error), AuthErrorKind.phoneNotVerified);
  });

  test('classifies login reply asking to confirm the phone via SMS', () {
    final error = from(403, {
      'message': 'Подтвердите номер телефона через SMS',
    });
    expect(classifyAuthError(error), AuthErrorKind.phoneNotVerified);
  });

  test('classifies timeout', () {
    const error = ApiException('Connection timeout. Try again.');
    expect(classifyAuthError(error), AuthErrorKind.timeout);
  });
}
