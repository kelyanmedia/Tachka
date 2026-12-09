import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'models/user_promo_code.dart';
import 'promo_codes_api.dart';

class PromoCodesRepository {
  const PromoCodesRepository(this._api);

  final PromoCodesApi _api;

  Future<List<UserPromoCode>> fetchPromoCodes() async {
    try {
      return await _api.fetchPromoCodes();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<UserPromoCode> fetchPromoCodeById(String id) async {
    try {
      return await _api.fetchPromoCodeById(id);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
