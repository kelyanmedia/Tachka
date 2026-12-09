import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'models/user_status.dart';
import 'user_status_api.dart';

class UserStatusRepository {
  const UserStatusRepository(this._api);

  final UserStatusApi _api;

  Future<UserStatus> fetchUserStatus() async {
    try {
      return await _api.fetchUserStatus();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
