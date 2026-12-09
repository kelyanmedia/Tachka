import '../../../../core/config/app_config.dart';

class ProductVideo {
  const ProductVideo({
    this.id = '',
    this.url = '',
    this.thumbnailUrl = '',
    this.title = '',
  });

  final String id;
  final String url;
  final String thumbnailUrl;
  final String title;

  bool get hasPlayableUrl => url.trim().isNotEmpty;

  factory ProductVideo.fromJson(Map<String, dynamic> json) {
    return ProductVideo(
      id: '${json['id'] ?? ''}',
      url: _resolveUrl(
        _firstString(json, const [
          'url',
          'video_url',
          'video',
          'src',
          'file',
          'path',
        ]),
      ),
      thumbnailUrl: _resolveUrl(
        _firstString(json, const [
          'thumbnail_url',
          'thumbnail',
          'poster',
          'poster_url',
          'preview',
          'image',
          'cover',
        ]),
      ),
      title: _firstString(json, const ['title', 'name', 'label']) ?? '',
    );
  }

  static List<ProductVideo> listFromJson(dynamic value) {
    if (value is List) {
      return value
          .map((item) {
            if (item is Map<String, dynamic>) {
              return ProductVideo.fromJson(item);
            }
            if (item is Map) {
              return ProductVideo.fromJson(Map<String, dynamic>.from(item));
            }
            if (item is String && item.trim().isNotEmpty) {
              return ProductVideo(url: _resolveUrl(item));
            }
            return null;
          })
          .whereType<ProductVideo>()
          .where((video) => video.hasPlayableUrl)
          .toList(growable: false);
    }

    if (value is Map<String, dynamic>) {
      final video = ProductVideo.fromJson(value);
      return video.hasPlayableUrl ? [video] : const [];
    }

    if (value is Map) {
      final video = ProductVideo.fromJson(Map<String, dynamic>.from(value));
      return video.hasPlayableUrl ? [video] : const [];
    }

    if (value is String && value.trim().isNotEmpty) {
      return [ProductVideo(url: _resolveUrl(value))];
    }

    return const [];
  }

  /// Reads video payload from a product JSON object.
  static List<ProductVideo> fromProductJson(Map<String, dynamic> json) {
    // Live API uses `video_review` on product detail.
    for (final key in const [
      'video_review',
      'videos',
      'video_reviews',
      'review_videos',
      'product_videos',
    ]) {
      final list = listFromJson(json[key]);
      if (list.isNotEmpty) return list;
    }

    final single = listFromJson(
      json['video'] ?? json['video_url'] ?? json['review_video'],
    );
    if (single.isNotEmpty) {
      final first = single.first;
      final thumb = _resolveUrl(
        _firstString(json, const [
          'video_thumbnail',
          'video_thumbnail_url',
          'video_poster',
          'poster',
        ]),
      );
      if (thumb.isNotEmpty && first.thumbnailUrl.isEmpty) {
        return [
          ProductVideo(
            id: first.id,
            url: first.url,
            thumbnailUrl: thumb,
            title: first.title,
          ),
        ];
      }
      return single;
    }

    return const [];
  }

  static String? _firstString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value == null) continue;
      final text = value.toString().trim();
      if (text.isNotEmpty) return text;
    }
    return null;
  }

  static String _resolveUrl(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return trimmed;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (trimmed.startsWith('/')) {
      return '${Uri.parse(AppConfig.apiBaseUrl).origin}$trimmed';
    }
    return trimmed;
  }
}
