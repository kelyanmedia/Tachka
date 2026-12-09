import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_provider.dart';
import 'models/address_suggestion.dart';

abstract final class AddressSearchEndpoints {
  static const suggestions = '/v1/addresses/suggestions';
  static const resolve = '/v1/addresses/resolve';
}

class AddressSearchExpiredException implements Exception {
  const AddressSearchExpiredException();
}

class AddressSearchApi {
  const AddressSearchApi(this._dio);

  final Dio _dio;

  Future<List<AddressSuggestion>> suggestions(
    String query, {
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        AddressSearchEndpoints.suggestions,
        queryParameters: {'query': query},
        cancelToken: cancelToken,
      );
      return AddressSuggestion.listFromResponse(response.data ?? {});
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) rethrow;
      throw ApiException.fromDio(error);
    }
  }

  /// [placeId] is sent unchanged. Dio URL-encodes the query value.
  Future<ResolvedAddress> resolve(
    String placeId, {
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        AddressSearchEndpoints.resolve,
        queryParameters: {'place_id': placeId},
        cancelToken: cancelToken,
      );
      return ResolvedAddress.fromResponse(response.data ?? {});
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) rethrow;
      if (_isExpired(error)) throw const AddressSearchExpiredException();
      throw ApiException.fromDio(error);
    }
  }

  static bool _isExpired(DioException error) {
    final data = error.response?.data;
    if (data is! Map) return false;

    const code = 'address_search_expired';
    for (final key in ['code', 'error', 'error_code', 'message']) {
      final value = data[key]?.toString() ?? '';
      if (value.contains(code)) return true;
    }

    final errors = data['errors'];
    if (errors is Map && errors.containsKey(code)) return true;
    return false;
  }
}

final addressSearchApiProvider = Provider<AddressSearchApi>((ref) {
  return AddressSearchApi(ref.watch(dioProvider));
});
