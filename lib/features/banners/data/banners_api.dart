import 'package:dio/dio.dart';

import 'models/app_banner.dart';

abstract final class BannersEndpoints {
  static const banners = '/v1/banners';
}

class BannersApi {
  const BannersApi(this._dio);

  final Dio _dio;

  Future<List<AppBanner>> fetchBanners() async {
    final response = await _dio.get<Map<String, dynamic>>(BannersEndpoints.banners);

    return AppBanner.listFromResponse(response.data ?? {});
  }
}
