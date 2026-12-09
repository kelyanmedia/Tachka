import 'package:dio/dio.dart';

import 'models/home_feed.dart';

abstract final class HomeEndpoints {
  static const home = '/v1/home';
}

class HomeApi {
  const HomeApi(this._dio);

  final Dio _dio;

  Future<HomeFeed> fetchHome() async {
    final response = await _dio.get<Map<String, dynamic>>(HomeEndpoints.home);
    return HomeFeed.fromResponse(response.data ?? {});
  }
}
