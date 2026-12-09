import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../auth/data/models/message_response.dart';
import 'models/create_profile_address_request.dart';
import 'models/create_profile_address_result.dart';
import 'models/profile_address.dart';
import 'models/remote_user_profile.dart';
import 'models/update_profile_request.dart';
import 'models/update_profile_result.dart';
import 'profile_api.dart';

class ProfileRepository {
  const ProfileRepository(this._api);

  final ProfileApi _api;

  Future<RemoteUserProfile> fetchProfile() async {
    try {
      return await _api.fetchProfile();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<UpdateProfileResult> updateProfile(
    UpdateProfileRequest request,
  ) async {
    try {
      return await _api.updateProfile(request);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<List<ProfileAddress>> fetchAddresses() async {
    try {
      return await _api.fetchAddresses();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<ProfileAddress> fetchAddressById(int addressId) async {
    try {
      return await _api.fetchAddressById(addressId);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<CreateProfileAddressResult> createAddress(
    CreateProfileAddressRequest request,
  ) async {
    try {
      return await _api.createAddress(request);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<CreateProfileAddressResult> updateAddress(
    int addressId,
    CreateProfileAddressRequest request,
  ) async {
    try {
      return await _api.updateAddress(addressId, request);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<MessageResponse> deleteAddress(int addressId) async {
    try {
      return await _api.deleteAddress(addressId);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<CreateProfileAddressResult> setPrimaryAddress(int addressId) async {
    try {
      return await _api.setPrimaryAddress(addressId);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<UpdateProfileResult> uploadAvatar({
    required String filePath,
    String? fileName,
  }) async {
    try {
      return await _api.uploadAvatar(
        filePath: filePath,
        fileName: fileName,
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<UpdateProfileResult> deleteAvatar() async {
    try {
      return await _api.deleteAvatar();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
