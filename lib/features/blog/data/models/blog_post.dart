import '../../../../core/config/app_config.dart';
import '../../../../core/json/json_parsers.dart';

class BlogPost {
  const BlogPost({
    required this.id,
    required this.title,
    required this.excerpt,
    required this.body,
    required this.date,
    required this.image,
    this.categorySlug = '',
    this.tags = const [],
  });

  final String id;
  final String title;
  final String excerpt;
  final String body;
  final String date;
  final String image;
  final String categorySlug;
  final List<String> tags;

  bool get hasNetworkImage {
    final value = image.trim();
    return value.startsWith('http://') ||
        value.startsWith('https://') ||
        value.startsWith('/');
  }

  String get imageUrl => _resolveUrl(image);

  factory BlogPost.summary(String slug) {
    return BlogPost(
      id: slug,
      title: slug,
      excerpt: '',
      body: '',
      date: '',
      image: '',
    );
  }

  factory BlogPost.fromJson(Map<String, dynamic> json) {
    final slug = JsonParsers.asString(json['slug']);
    final excerpt = JsonParsers.asString(json['excerpt']);
    final shortDescription = JsonParsers.asString(json['short_description']);
    final description = JsonParsers.asString(json['description']);
    final body = JsonParsers.asString(json['body']);
    final content = JsonParsers.asString(json['content']);
    final publishedAt = JsonParsers.asString(json['published_at']);

    return BlogPost(
      id: slug.isNotEmpty ? slug : JsonParsers.asString(json['id']),
      title: JsonParsers.asString(json['title']),
      excerpt: excerpt.isNotEmpty
          ? excerpt
          : (shortDescription.isNotEmpty ? shortDescription : description),
      body: body.isNotEmpty ? body : content,
      date: _formatDate(publishedAt.isEmpty ? null : publishedAt),
      image: JsonParsers.asString(json['image']),
      categorySlug: _parseCategorySlug(json['category']),
      tags: _parseTags(json['tags']),
    );
  }

  static String _parseCategorySlug(dynamic value) {
    if (value is Map) {
      return JsonParsers.asString(value['slug'] ?? value['code'] ?? value['id']);
    }
    return JsonParsers.asString(value);
  }

  static List<String> _parseTags(dynamic value) {
    if (value is! List) return const [];

    return value
        .whereType<String>()
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toList();
  }

  static List<dynamic> extractItems(dynamic data) {
    if (data is List) return data;
    if (data is Map<String, dynamic> && data['data'] is List) {
      return data['data'] as List;
    }
    return const [];
  }

  static List<String> extractSlugs(dynamic data) {
    return extractItems(data)
        .whereType<String>()
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  static Map<String, dynamic>? extractArticleJson(dynamic data) {
    if (data is Map<String, dynamic>) {
      final nested = data['data'];
      if (nested is Map<String, dynamic>) {
        return nested;
      }
      return data;
    }
    return null;
  }

  static String _formatDate(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return '';

    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;

    final day = parsed.day.toString().padLeft(2, '0');
    final month = parsed.month.toString().padLeft(2, '0');
    return '$day.$month.${parsed.year}';
  }

  static String _resolveUrl(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return trimmed;
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    final origin = Uri.parse(AppConfig.apiBaseUrl).origin;
    return trimmed.startsWith('/') ? '$origin$trimmed' : '$origin/$trimmed';
  }
}
