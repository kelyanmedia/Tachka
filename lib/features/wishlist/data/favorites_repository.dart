import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../products/data/models/products_page_result.dart';
import 'favorites_api.dart';
import 'models/favorite_toggle_result.dart';

class FavoritesRepository {
  const FavoritesRepository(this._api);

  final FavoritesApi _api;

  Future<ProductsPageResult> fetchFavorites({int page = 1}) async {
    try {
      return await _api.fetchFavorites(page: page);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<FavoriteToggleResult> toggleFavorite(int productId) async {
    try {
      return await _api.toggleFavorite(productId);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
