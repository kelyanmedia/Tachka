import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'loyalty_api.dart';
import 'models/loyalty_status.dart';
import 'models/loyalty_tier.dart';

class LoyaltyRepository {
  const LoyaltyRepository(this._api);

  final LoyaltyApi _api;

  Future<List<LoyaltyTier>> fetchTiers() async {
    try {
      return await _api.fetchTiers();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<LoyaltyStatus> fetchStatus() async {
    try {
      return await _api.fetchStatus();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
