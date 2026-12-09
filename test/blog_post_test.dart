import 'package:carpro_uz/features/blog/data/models/blog_category.dart';
import 'package:carpro_uz/features/blog/data/models/blog_post.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('BlogCategoryItem parses /v1/blog/categories response', () {
    final categories = BlogCategoryItem.listFromResponse({
      'data': [
        {'slug': 'news', 'label': 'Новости'},
        {'slug': 'care-tips', 'label': 'Советы по уходу'},
      ],
    });

    expect(categories, hasLength(2));
    expect(categories.first.slug, 'news');
    expect(categories.first.label, 'Новости');
    expect(categories.last.slug, 'care-tips');
  });

  test('BlogPost parses root-level string array from /v1/blog/articles', () {
    final slugs = BlogPost.extractSlugs([
      'spring-cleaning',
      'detailing-tips',
    ]);

    expect(slugs, ['spring-cleaning', 'detailing-tips']);
  });

  test('BlogPost parses /v1/blog/articles/{slug} response', () {
    final json = BlogPost.extractArticleJson({
      'data': {
        'title': 'Spring cleaning',
        'slug': 'spring-cleaning',
        'excerpt': 'Short text',
        'body': 'Long text',
        'image': '/storage/blog/spring.png',
        'published_at': '2026-04-27T10:00:00Z',
        'category': 'news',
        'tags': ['wash', 'spring'],
      },
    });

    expect(json, isNotNull);
    final post = BlogPost.fromJson(json!);

    expect(post.id, 'spring-cleaning');
    expect(post.title, 'Spring cleaning');
    expect(post.excerpt, 'Short text');
    expect(post.body, 'Long text');
    expect(post.date, '27.04.2026');
    expect(post.categorySlug, 'news');
    expect(post.tags, ['wash', 'spring']);
    expect(post.imageUrl, endsWith('/storage/blog/spring.png'));
  });

  test('BlogPost parses article objects', () {
    final posts = BlogPost.extractItems({
      'data': [
        {
          'slug': 'spring-cleaning',
          'title': 'Spring cleaning',
          'description': 'Short text',
          'body': 'Long text',
          'image': '/storage/blog/spring.png',
          'published_at': '2026-04-27T10:00:00Z',
          'category': 'news',
        },
      ],
    })
        .whereType<Map<String, dynamic>>()
        .map(BlogPost.fromJson)
        .toList();

    expect(posts, hasLength(1));
    expect(posts.first.id, 'spring-cleaning');
    expect(posts.first.title, 'Spring cleaning');
    expect(posts.first.excerpt, 'Short text');
    expect(posts.first.body, 'Long text');
    expect(posts.first.date, '27.04.2026');
    expect(posts.first.categorySlug, 'news');
    expect(posts.first.imageUrl, endsWith('/storage/blog/spring.png'));
  });
}
