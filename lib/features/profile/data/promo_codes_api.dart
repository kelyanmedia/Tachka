import 'package:dio/dio.dart';

import 'models/user_promo_code.dart';

abstract final class PromoCodesEndpoints {
  static const promoCodes = '/v1/promo-codes';

  static String byId(String id) => '$promoCodes/$id';
}

class PromoCodesApi {
  const PromoCodesApi(this._dio);

  final Dio _dio;

  Future<List<UserPromoCode>> fetchPromoCodes() async {
    final response = await _dio.get<Map<String, dynamic>>(
      PromoCodesEndpoints.promoCodes,
    );

    return UserPromoCode.listFromResponse(response.data ?? {});
  }

  Future<UserPromoCode> fetchPromoCodeById(String id) async {
    final response = await _dio.get<Map<String, dynamic>>(
      PromoCodesEndpoints.byId(id),
    );

    final data = response.data?['data'];
    if (data is Map<String, dynamic>) {
      return UserPromoCode.fromJson(data);
    }

    final list = UserPromoCode.listFromResponse(response.data ?? {});
    if (list.isNotEmpty) {
      return list.first;
    }

    throw FormatException('Invalid promo code response for id: $id');
  }
}
