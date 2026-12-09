import 'package:dio/dio.dart';

import 'models/blog_category.dart';
import 'models/blog_post.dart';

abstract final class BlogEndpoints {
  static const articles = '/v1/blog/articles';
  static const categories = '/v1/blog/categories';
}

class BlogApi {
  const BlogApi(this._dio);

  final Dio _dio;

  Future<List<BlogPost>> fetchArticles() async {
    final response = await _dio.get<dynamic>(BlogEndpoints.articles);
    final items = BlogPost.extractItems(response.data);

    if (items.isEmpty) {
      return const [];
    }

    if (items.first is String) {
      final slugs = BlogPost.extractSlugs(response.data);
      if (slugs.isEmpty) {
        return const [];
      }

      final articles = await Future.wait(
        slugs.map(_fetchArticleSafe),
      );
      return articles;
    }

    return items
        .whereType<Map<String, dynamic>>()
        .map(BlogPost.fromJson)
        .where((post) => post.id.isNotEmpty)
        .toList();
  }

  Future<BlogPost> fetchArticle(String slug) async {
    final response = await _dio.get<dynamic>(
      '${BlogEndpoints.articles}/$slug',
    );

    final json = BlogPost.extractArticleJson(response.data);
    if (json == null) {
      return BlogPost.summary(slug);
    }

    final post = BlogPost.fromJson(json);
    if (post.id.isEmpty) {
      return BlogPost(
        id: slug,
        title: post.title,
        excerpt: post.excerpt,
        body: post.body,
        date: post.date,
        image: post.image,
        categorySlug: post.categorySlug,
        tags: post.tags,
      );
    }

    return post;
  }

  Future<BlogPost> _fetchArticleSafe(String slug) async {
    try {
      return await fetchArticle(slug);
    } on DioException {
      return BlogPost.summary(slug);
    }
  }

  Future<List<BlogCategoryItem>> fetchCategories() async {
    final response =
        await _dio.get<Map<String, dynamic>>(BlogEndpoints.categories);

    return BlogCategoryItem.listFromResponse(response.data ?? {});
  }
}
