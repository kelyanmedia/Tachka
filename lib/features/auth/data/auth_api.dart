import 'package:dio/dio.dart';

import 'models/auth_user.dart';
import 'models/login_request.dart';
import 'models/me_response.dart';
import 'models/message_response.dart';
import 'models/otp_request.dart';
import 'models/otp_request_response.dart';
import 'models/otp_verify_request.dart';
import 'models/register_request.dart';
import 'models/register_response.dart';
import 'models/reset_password_request.dart';

abstract final class AuthEndpoints {
  static const register = '/v1/auth/register';
  static const login = '/v1/auth/login';
  static const otpRequest = '/v1/auth/otp/request';
  static const otpVerify = '/v1/auth/otp/verify';
  static const forgotPassword = '/v1/auth/forgot-password';
  static const resetPassword = '/v1/auth/reset-password';
  static const refresh = '/v1/auth/refresh';
  static const me = '/v1/auth/me';
  static const logout = '/v1/auth/logout';
  static const deleteAccount = '/v1/auth/account';
}

class AuthApi {
  const AuthApi(this._dio);

  final Dio _dio;

  Future<RegisterResult> register(RegisterRequest request) async {
    final response = await _dio.post<dynamic>(
      AuthEndpoints.register,
      data: request.toJson(),
    );

    final raw = response.data;
    final json = raw is Map<String, dynamic>
        ? raw
        : raw is Map
            ? Map<String, dynamic>.from(raw)
            : <String, dynamic>{};

    return RegisterResult(
      statusCode: response.statusCode ?? 0,
      response: RegisterResponse.fromJson(json),
    );
  }

  Future<RegisterResponse> login(LoginRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      AuthEndpoints.login,
      data: request.toJson(),
    );

    return RegisterResponse.fromJson(response.data ?? {});
  }

  Future<OtpRequestResponse> requestOtp(OtpRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      AuthEndpoints.otpRequest,
      data: request.toJson(),
    );

    return OtpRequestResponse.fromJson(response.data ?? {});
  }

  Future<RegisterResponse> verifyOtp(OtpVerifyRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      AuthEndpoints.otpVerify,
      data: request.toJson(),
    );

    return RegisterResponse.fromJson(response.data ?? {});
  }

  Future<OtpRequestResponse> forgotPassword(OtpRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      AuthEndpoints.forgotPassword,
      data: request.toJson(),
    );

    return OtpRequestResponse.fromJson(response.data ?? {});
  }

  Future<MessageResponse> resetPassword(ResetPasswordRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      AuthEndpoints.resetPassword,
      data: request.toJson(),
    );

    return MessageResponse.fromJson(response.data ?? {});
  }

  Future<RegisterResponse> refresh() async {
    final response = await _dio.post<Map<String, dynamic>>(
      AuthEndpoints.refresh,
    );

    return RegisterResponse.fromJson(response.data ?? {});
  }

  Future<AuthUser> getMe() async {
    final response = await _dio.get<Map<String, dynamic>>(AuthEndpoints.me);

    return MeResponse.fromJson(response.data ?? {}).user;
  }

  Future<MessageResponse> logout() async {
    final response = await _dio.post<Map<String, dynamic>>(
      AuthEndpoints.logout,
    );

    return MessageResponse.fromJson(response.data ?? {});
  }

  Future<MessageResponse> deleteAccount() async {
    final response = await _dio.delete<Map<String, dynamic>>(
      AuthEndpoints.deleteAccount,
    );

    return MessageResponse.fromJson(response.data ?? {});
  }
}
