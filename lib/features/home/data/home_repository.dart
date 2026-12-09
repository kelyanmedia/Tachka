import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'home_api.dart';
import 'models/home_feed.dart';

class HomeRepository {
  const HomeRepository(this._api);

  final HomeApi _api;

  Future<HomeFeed> fetchHome() async {
    try {
      return await _api.fetchHome();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
