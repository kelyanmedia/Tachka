import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'config_api.dart';
import 'models/remote_app_config.dart';

class ConfigRepository {
  const ConfigRepository(this._api);

  final ConfigApi _api;

  Future<RemoteAppConfig> fetchConfig() async {
    try {
      return await _api.fetchConfig();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
