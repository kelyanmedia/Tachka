import 'package:dio/dio.dart';

import '../../auth/data/models/message_response.dart';
import 'models/create_profile_address_request.dart';
import 'models/create_profile_address_result.dart';
import 'models/profile_address.dart';
import 'models/remote_user_profile.dart';
import 'models/update_profile_request.dart';
import 'models/update_profile_result.dart';

abstract final class ProfileEndpoints {
  static const profile = '/v1/profile';
  static const addresses = '/v1/profile/addresses';
  static const avatar = '/v1/profile/avatar';

  static String addressById(int addressId) => '$addresses/$addressId';

  static String addressPrimary(int addressId) =>
      '$addresses/$addressId/primary';
}

class ProfileApi {
  const ProfileApi(this._dio);

  final Dio _dio;

  Future<RemoteUserProfile> fetchProfile() async {
    final response = await _dio.get<Map<String, dynamic>>(
      ProfileEndpoints.profile,
    );

    return RemoteUserProfile.fromResponse(response.data ?? {});
  }

  Future<UpdateProfileResult> updateProfile(
    UpdateProfileRequest request,
  ) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      ProfileEndpoints.profile,
      data: request.toJson(),
    );

    return UpdateProfileResult.fromResponse(response.data ?? {});
  }

  Future<List<ProfileAddress>> fetchAddresses() async {
    final response = await _dio.get<Map<String, dynamic>>(
      ProfileEndpoints.addresses,
    );

    return ProfileAddress.listFromResponse(response.data ?? {});
  }

  Future<ProfileAddress> fetchAddressById(int addressId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ProfileEndpoints.addressById(addressId),
    );

    return ProfileAddress.fromResponse(response.data ?? {});
  }

  Future<CreateProfileAddressResult> createAddress(
    CreateProfileAddressRequest request,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ProfileEndpoints.addresses,
      data: request.toJson(),
    );

    return CreateProfileAddressResult.fromResponse(response.data ?? {});
  }

  Future<CreateProfileAddressResult> updateAddress(
    int addressId,
    CreateProfileAddressRequest request,
  ) async {
    final response = await _dio.put<Map<String, dynamic>>(
      ProfileEndpoints.addressById(addressId),
      data: request.toJson(),
    );

    return CreateProfileAddressResult.fromResponse(response.data ?? {});
  }

  Future<MessageResponse> deleteAddress(int addressId) async {
    final response = await _dio.delete<Map<String, dynamic>>(
      ProfileEndpoints.addressById(addressId),
    );

    return MessageResponse.fromJson(response.data ?? {});
  }

  Future<CreateProfileAddressResult> setPrimaryAddress(int addressId) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ProfileEndpoints.addressPrimary(addressId),
    );

    return CreateProfileAddressResult.fromResponse(response.data ?? {});
  }

  Future<UpdateProfileResult> uploadAvatar({
    required String filePath,
    String? fileName,
  }) async {
    final name = (fileName != null && fileName.trim().isNotEmpty)
        ? fileName.trim()
        : filePath.split(RegExp(r'[/\\]')).last;

    final formData = FormData.fromMap({
      'avatar': await MultipartFile.fromFile(
        filePath,
        filename: name.isEmpty ? 'avatar.jpg' : name,
      ),
    });

    final response = await _dio.post<Map<String, dynamic>>(
      ProfileEndpoints.avatar,
      data: formData,
      options: Options(
        contentType: Headers.multipartFormDataContentType,
      ),
    );

    return UpdateProfileResult.fromResponse(response.data ?? {});
  }

  Future<UpdateProfileResult> deleteAvatar() async {
    final response = await _dio.delete<Map<String, dynamic>>(
      ProfileEndpoints.avatar,
    );

    return UpdateProfileResult.fromResponse(response.data ?? {});
  }
}
