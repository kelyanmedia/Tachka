import 'package:dio/dio.dart';

import 'models/app_promotion.dart';

abstract final class PromotionsEndpoints {
  static const promotions = '/v1/promotions';
}

class PromotionsApi {
  const PromotionsApi(this._dio);

  final Dio _dio;

  Future<List<AppPromotion>> fetchPromotions() async {
    final response =
        await _dio.get<Map<String, dynamic>>(PromotionsEndpoints.promotions);

    return AppPromotion.listFromResponse(response.data ?? {});
  }
}
