import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/network/dio_provider.dart';
import '../data/blog_api.dart';
import '../data/blog_repository.dart';
import '../data/models/blog_category.dart';
import '../data/models/blog_post.dart';

final blogApiProvider = Provider<BlogApi>((ref) {
  return BlogApi(ref.watch(dioProvider));
});

final blogRepositoryProvider = Provider<BlogRepository>((ref) {
  return BlogRepository(ref.watch(blogApiProvider));
});

final blogSelectedCategorySlugProvider = StateProvider<String?>((ref) => null);

final blogCategoriesProvider = FutureProvider<List<BlogCategoryItem>>((ref) async {
  return ref.read(blogRepositoryProvider).fetchCategories();
});

final effectiveBlogCategorySlugProvider = Provider<String>((ref) {
  final selected = ref.watch(blogSelectedCategorySlugProvider);
  if (selected != null && selected.isNotEmpty) {
    return selected;
  }

  final categories = ref.watch(blogCategoriesProvider).when(
        data: (items) => items,
        loading: () => const <BlogCategoryItem>[],
        error: (_, _) => const <BlogCategoryItem>[],
      );
  return categories.isNotEmpty ? categories.first.slug : '';
});

final blogArticlesProvider = FutureProvider<List<BlogPost>>((ref) async {
  return ref.read(blogRepositoryProvider).fetchArticles();
});

final filteredBlogPostsProvider = Provider<AsyncValue<List<BlogPost>>>((ref) {
  final categorySlug = ref.watch(effectiveBlogCategorySlugProvider);
  return ref.watch(blogArticlesProvider).whenData(
        (posts) {
          if (categorySlug.isEmpty) {
            return posts;
          }

          return posts
              .where((post) => post.categorySlug == categorySlug)
              .toList();
        },
      );
});

final blogPostByIdProvider =
    FutureProvider.family<BlogPost?, String>((ref, id) async {
  final articles = await ref.watch(blogArticlesProvider.future);
  final cached = _findPost(articles, id);
  if (cached != null && _hasContent(cached)) {
    return cached;
  }

  final fetched = await ref.read(blogRepositoryProvider).fetchArticle(id);
  return fetched.id.isEmpty ? null : fetched;
});

final otherBlogPostsProvider =
    Provider.family<AsyncValue<List<BlogPost>>, String>((ref, currentId) {
  return ref.watch(blogArticlesProvider).whenData(
        (posts) => posts.where((post) => post.id != currentId).toList(),
      );
});

BlogPost? _findPost(List<BlogPost> posts, String id) {
  for (final post in posts) {
    if (post.id == id) {
      return post;
    }
  }
  return null;
}

bool _hasContent(BlogPost post) {
  // List payload has title/excerpt only. Detail needs /articles/{slug} for body.
  return post.body.trim().isNotEmpty;
}
