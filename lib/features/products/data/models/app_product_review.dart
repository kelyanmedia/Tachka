import '../../../../core/config/app_config.dart';

class AppProductReview {
  const AppProductReview({
    required this.id,
    required this.authorName,
    required this.rating,
    required this.text,
    this.imageUrls = const [],
    this.verifiedPurchase = false,
    this.authorAvatarUrl,
  });

  final String id;
  final String authorName;
  final double rating;
  final String text;
  final List<String> imageUrls;
  final bool verifiedPurchase;
  final String? authorAvatarUrl;

  factory AppProductReview.fromJson(Map<String, dynamic> json) {
    return AppProductReview(
      id: '${json['id'] ?? ''}',
      authorName: _parseAuthor(json),
      rating: _parseRating(json['rating']),
      text: _parseText(json),
      imageUrls: _parseImages(json),
      verifiedPurchase: _parseVerifiedPurchase(json),
      authorAvatarUrl: _parseAvatar(json),
    );
  }

  static String _parseAuthor(Map<String, dynamic> json) {
    final user = json['user'];
    if (user is Map<String, dynamic>) {
      final name = user['name'] ?? user['full_name'] ?? user['username'];
      if (name != null && name.toString().trim().isNotEmpty) {
        return name.toString().trim();
      }
    }

    for (final key in ['user_name', 'author_name', 'author', 'name']) {
      final value = json[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }

    return '';
  }

  static double _parseRating(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String _parseText(Map<String, dynamic> json) {
    for (final key in ['body', 'text', 'comment', 'content', 'review']) {
      final value = json[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }

    return '';
  }

  static bool _parseVerifiedPurchase(Map<String, dynamic> json) {
    for (final key in [
      'is_verified_purchase',
      'verified_purchase',
      'is_purchased',
      'purchased',
    ]) {
      final value = json[key];
      if (value is bool) {
        return value;
      }
      if (value != null) {
        final normalized = value.toString().trim().toLowerCase();
        if (normalized == 'true' || normalized == '1') {
          return true;
        }
        if (normalized == 'false' || normalized == '0') {
          return false;
        }
      }
    }

    return false;
  }

  static String? _parseAvatar(Map<String, dynamic> json) {
    final user = json['user'];
    if (user is Map<String, dynamic>) {
      for (final key in ['avatar', 'avatar_url', 'photo', 'image']) {
        final resolved = _resolveImage(user[key]);
        if (resolved != null) return resolved;
      }
    }

    for (final key in ['avatar', 'author_avatar', 'user_avatar', 'photo']) {
      final resolved = _resolveImage(json[key]);
      if (resolved != null) return resolved;
    }

    return null;
  }

  static List<String> _parseImages(Map<String, dynamic> json) {
    for (final key in ['images', 'photos', 'attachments', 'media']) {
      final value = json[key];
      if (value is! List) {
        continue;
      }

      final urls = <String>[];
      for (final item in value) {
        final resolved = _resolveImage(item);
        if (resolved != null) {
          urls.add(resolved);
        }
      }

      if (urls.isNotEmpty) {
        return urls;
      }
    }

    return const [];
  }

  static String? _resolveImage(dynamic value) {
    if (value is String) {
      return _resolveUrl(value);
    }

    if (value is Map<String, dynamic>) {
      for (final key in ['url', 'path', 'image', 'src']) {
        final nested = value[key];
        if (nested is String && nested.trim().isNotEmpty) {
          return _resolveUrl(nested);
        }
      }
    }

    return null;
  }

  static String? _resolveUrl(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    final origin = Uri.parse(AppConfig.apiBaseUrl).origin;
    return trimmed.startsWith('/') ? '$origin$trimmed' : '$origin/$trimmed';
  }
}
