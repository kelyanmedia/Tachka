import 'package:dio/dio.dart';

import 'models/app_brand.dart';

abstract final class BrandsEndpoints {
  static const brands = '/v1/brands';
}

class BrandsApi {
  const BrandsApi(this._dio);

  final Dio _dio;

  Future<List<AppBrand>> fetchBrands() async {
    final response =
        await _dio.get<Map<String, dynamic>>(BrandsEndpoints.brands);

    return AppBrand.listFromResponse(response.data ?? {});
  }
}
