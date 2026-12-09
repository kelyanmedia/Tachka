import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/storage/token_storage.dart';
import 'auth_api.dart';
import 'models/login_request.dart';
import 'models/message_response.dart';
import 'models/auth_user.dart';
import 'models/otp_request.dart';
import 'models/otp_request_response.dart';
import 'models/otp_verify_request.dart';
import 'models/register_request.dart';
import 'models/register_response.dart';
import 'models/reset_password_request.dart';

class AuthRepository {
  const AuthRepository(this._api, this._tokenStorage);

  final AuthApi _api;
  final TokenStorage _tokenStorage;

  Future<RegisterResult> register({
    required String name,
    required String phone,
    required String password,
    String? email,
    String? code,
  }) async {
    try {
      final result = await _api.register(
        RegisterRequest(
          name: name,
          phone: phone,
          password: password,
          email: email,
          code: code,
        ),
      );

      if (result.authorized) {
        await _tokenStorage.writeAccessToken(result.response.token);
      }

      return result;
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<RegisterResponse> login({
    required String login,
    required String password,
  }) async {
    try {
      final response = await _api.login(
        LoginRequest(login: login, password: password),
      );

      if (response.token.isNotEmpty && response.user.phoneVerified) {
        await _tokenStorage.writeAccessToken(response.token);
      }

      return response;
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<OtpRequestResponse> requestOtp({required String phone}) async {
    try {
      return await _api.requestOtp(OtpRequest(phone: phone));
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<RegisterResponse> verifyOtp({
    required String phone,
    required String code,
    required String name,
  }) async {
    try {
      final response = await _api.verifyOtp(
        OtpVerifyRequest(phone: phone, code: code, name: name),
      );

      if (response.token.isNotEmpty) {
        await _tokenStorage.writeAccessToken(response.token);
      }

      return response;
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<OtpRequestResponse> forgotPassword({required String phone}) async {
    try {
      return await _api.forgotPassword(OtpRequest(phone: phone));
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<MessageResponse> resetPassword({
    required String phone,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      return await _api.resetPassword(
        ResetPasswordRequest(
          phone: phone,
          code: code,
          password: password,
          passwordConfirmation: passwordConfirmation,
        ),
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<RegisterResponse> refresh() async {
    try {
      final response = await _api.refresh();

      if (response.token.isNotEmpty) {
        await _tokenStorage.writeAccessToken(response.token);
      }

      return response;
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<AuthUser> getMe() async {
    try {
      return await _api.getMe();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<MessageResponse> logout() async {
    try {
      return await _api.logout();
    } on DioException catch (error) {
      final apiException = ApiException.fromDio(error);
      if (apiException.statusCode == 401) {
        return MessageResponse(message: apiException.message);
      }
      throw apiException;
    } finally {
      await _tokenStorage.clear();
    }
  }

  Future<MessageResponse> deleteAccount() async {
    try {
      return await _api.deleteAccount();
    } on DioException catch (error) {
      final apiException = ApiException.fromDio(error);
      if (apiException.statusCode == 401) {
        return MessageResponse(message: apiException.message);
      }
      throw apiException;
    } finally {
      await _tokenStorage.clear();
    }
  }
}
