import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'models/app_promotion.dart';
import 'promotions_api.dart';

class PromotionsRepository {
  const PromotionsRepository(this._api);

  final PromotionsApi _api;

  Future<List<AppPromotion>> fetchPromotions() async {
    try {
      return await _api.fetchPromotions();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
