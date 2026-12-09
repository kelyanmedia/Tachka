import 'package:dio/dio.dart';

import '../../products/data/models/products_page_result.dart';
import 'models/favorite_toggle_result.dart';

abstract final class FavoritesEndpoints {
  static const favorites = '/v1/favorites';
  static const toggle = '/v1/favorites/toggle';
}

class FavoritesQuery {
  const FavoritesQuery({this.page = 1});

  final int page;

  Map<String, dynamic> toQueryParameters() {
    return {'page': page};
  }
}

class FavoritesApi {
  const FavoritesApi(this._dio);

  final Dio _dio;

  Future<ProductsPageResult> fetchFavorites({int page = 1}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      FavoritesEndpoints.favorites,
      queryParameters: FavoritesQuery(page: page).toQueryParameters(),
    );

    return ProductsPageResult.fromJson(response.data ?? {});
  }

  Future<FavoriteToggleResult> toggleFavorite(int productId) async {
    final response = await _dio.post<Map<String, dynamic>>(
      FavoritesEndpoints.toggle,
      data: {'product_id': productId},
    );

    return FavoriteToggleResult.fromJson(response.data ?? {});
  }
}
