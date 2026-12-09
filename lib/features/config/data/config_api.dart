import 'package:dio/dio.dart';

import 'models/remote_app_config.dart';

abstract final class ConfigEndpoints {
  static const config = '/v1/config';
}

class ConfigApi {
  const ConfigApi(this._dio);

  final Dio _dio;

  Future<RemoteAppConfig> fetchConfig() async {
    final response = await _dio.get<Map<String, dynamic>>(ConfigEndpoints.config);

    return RemoteAppConfig.fromJson(response.data ?? {});
  }
}
