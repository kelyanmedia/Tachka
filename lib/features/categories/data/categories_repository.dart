import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'categories_api.dart';
import 'models/app_category.dart';

class CategoriesRepository {
  const CategoriesRepository(this._api);

  final CategoriesApi _api;

  Future<List<AppCategory>> fetchCategories() async {
    try {
      return await _api.fetchCategories();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
