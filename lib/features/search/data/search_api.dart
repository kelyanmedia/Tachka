import 'package:dio/dio.dart';

import '../../products/data/models/products_page_result.dart';
import '../../products/data/products_api.dart';

abstract final class SearchEndpoints {
  static const search = '/v1/search';
}

class SearchApi {
  const SearchApi(this._dio);

  final Dio _dio;

  Future<ProductsPageResult> search(ProductsQuery query) async {
    final response = await _dio.get<Map<String, dynamic>>(
      SearchEndpoints.search,
      queryParameters: query.toSearchQueryParameters(),
      options: Options(listFormat: ListFormat.multiCompatible),
    );

    return ProductsPageResult.fromJson(response.data ?? {});
  }
}
