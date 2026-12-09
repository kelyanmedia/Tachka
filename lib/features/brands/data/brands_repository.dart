import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'brands_api.dart';
import 'models/app_brand.dart';

class BrandsRepository {
  const BrandsRepository(this._api);

  final BrandsApi _api;

  Future<List<AppBrand>> fetchBrands() async {
    try {
      return await _api.fetchBrands();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
