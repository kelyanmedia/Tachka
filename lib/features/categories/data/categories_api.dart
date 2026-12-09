import 'package:dio/dio.dart';

import 'models/app_category.dart';

abstract final class CategoriesEndpoints {
  static const categories = '/v1/categories';
}

class CategoriesApi {
  const CategoriesApi(this._dio);

  final Dio _dio;

  Future<List<AppCategory>> fetchCategories() async {
    final response =
        await _dio.get<Map<String, dynamic>>(CategoriesEndpoints.categories);

    return AppCategory.listFromResponse(response.data ?? {});
  }
}
