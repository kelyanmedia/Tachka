import 'package:dio/dio.dart';

import 'models/user_status.dart';

abstract final class UserStatusEndpoints {
  /// Live loyalty status. `/v1/user/status` is not implemented (404).
  static const userStatus = '/v1/loyalty/status';
}

class UserStatusApi {
  const UserStatusApi(this._dio);

  final Dio _dio;

  Future<UserStatus> fetchUserStatus() async {
    final response = await _dio.get<Map<String, dynamic>>(
      UserStatusEndpoints.userStatus,
    );

    return UserStatus.fromResponse(response.data ?? {});
  }
}
