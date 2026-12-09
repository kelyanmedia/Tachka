import 'package:dio/dio.dart';

import 'models/loyalty_status.dart';
import 'models/loyalty_tier.dart';

abstract final class LoyaltyEndpoints {
  static const tiers = '/v1/loyalty/tiers';
  static const status = '/v1/loyalty/status';
}

class LoyaltyApi {
  const LoyaltyApi(this._dio);

  final Dio _dio;

  Future<List<LoyaltyTier>> fetchTiers() async {
    final response = await _dio.get<Map<String, dynamic>>(
      LoyaltyEndpoints.tiers,
    );

    return LoyaltyTier.listFromResponse(response.data ?? {});
  }

  Future<LoyaltyStatus> fetchStatus() async {
    final response = await _dio.get<Map<String, dynamic>>(
      LoyaltyEndpoints.status,
    );

    return LoyaltyStatus.fromResponse(response.data ?? {});
  }
}
