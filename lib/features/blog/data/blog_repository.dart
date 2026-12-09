import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'models/blog_category.dart';
import 'models/blog_post.dart';
import 'blog_api.dart';

class BlogRepository {
  const BlogRepository(this._api);

  final BlogApi _api;

  Future<List<BlogPost>> fetchArticles() async {
    try {
      return await _api.fetchArticles();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<BlogPost> fetchArticle(String slug) async {
    try {
      return await _api.fetchArticle(slug);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<List<BlogCategoryItem>> fetchCategories() async {
    try {
      return await _api.fetchCategories();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
