import 'package:carpro_uz/core/network/api_exception.dart';
import 'package:carpro_uz/features/auth/data/models/register_request.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('register body sends code as a string and omits empty email', () {
    final withoutCode = RegisterRequest(
      name: 'Ali',
      phone: '+998901112233',
      password: 'secret1',
    );
    expect(withoutCode.toJson(), {
      'name': 'Ali',
      'phone': '+998901112233',
      'password': 'secret1',
    });

    final withCode = RegisterRequest(
      name: 'Ali',
      phone: '+998901112233',
      password: 'secret1',
      email: 'ali@example.com',
      code: '123456',
    );
    expect(withCode.toJson(), {
      'name': 'Ali',
      'phone': '+998901112233',
      'password': 'secret1',
      'email': 'ali@example.com',
      'code': '123456',
    });
    expect(withCode.toJson()['code'], isA<String>());
  });

  test('422 otp_mismatch exposes error.code', () {
    final exception = DioException(
      requestOptions: RequestOptions(path: '/v1/auth/register'),
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: RequestOptions(path: '/v1/auth/register'),
        statusCode: 422,
        data: {
          'message': 'The code is invalid.',
          'error': {'code': 'otp_mismatch'},
        },
      ),
    );

    final error = ApiException.fromDio(exception);

    expect(error.statusCode, 422);
    expect(error.errorCode, 'otp_mismatch');
    expect(error.isOtpMismatch, isTrue);
  });

  test('422 invalid_credentials exposes error.code', () {
    final exception = DioException(
      requestOptions: RequestOptions(path: '/v1/auth/login'),
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: RequestOptions(path: '/v1/auth/login'),
        statusCode: 422,
        data: {
          'message': 'Неверный логин или пароль',
          'error': {'code': 'invalid_credentials', 'type': 'authentication'},
        },
      ),
    );

    final error = ApiException.fromDio(exception);

    expect(error.statusCode, 422);
    expect(error.isInvalidCredentials, isTrue);
    expect(error.message, 'Неверный логин или пароль');
  });

  test('already registered phone fills fieldErrors', () {
    final exception = DioException(
      requestOptions: RequestOptions(path: '/v1/auth/register'),
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: RequestOptions(path: '/v1/auth/register'),
        statusCode: 422,
        data: {
          'message': 'Этот номер уже зарегистрирован',
          'error': {
            'code': 'validation',
            'type': 'validation',
            'details': {
              'phone': ['Этот номер уже зарегистрирован'],
            },
          },
        },
      ),
    );

    final error = ApiException.fromDio(exception);

    expect(error.fieldErrors['phone'], 'Этот номер уже зарегистрирован');
    expect(error.message, 'Этот номер уже зарегистрирован');
  });

  test('429 too many attempts is detected', () {
    final exception = DioException(
      requestOptions: RequestOptions(path: '/v1/auth/otp/request'),
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: RequestOptions(path: '/v1/auth/otp/request'),
        statusCode: 429,
        data: {'message': 'Too Many Attempts.'},
      ),
    );

    final error = ApiException.fromDio(exception);

    expect(error.statusCode, 429);
    expect(error.isTooManyAttempts, isTrue);
  });
}
