import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'banners_api.dart';
import 'models/app_banner.dart';

class BannersRepository {
  const BannersRepository(this._api);

  final BannersApi _api;

  Future<List<AppBanner>> fetchBanners() async {
    try {
      return await _api.fetchBanners();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
