import '../../../../core/config/app_config.dart';

class AppPromotion {
  const AppPromotion({
    required this.slug,
    required this.title,
    required this.description,
    required this.image,
    required this.ctaUrl,
  });

  final String slug;
  final String title;
  final String description;
  final String image;
  final String ctaUrl;

  String get imageUrl => _resolveUrl(image);

  factory AppPromotion.fromJson(Map<String, dynamic> json) {
    return AppPromotion(
      slug: json['slug'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      image: json['image'] as String? ?? '',
      ctaUrl: json['cta_url'] as String? ?? '',
    );
  }

  static List<AppPromotion> listFromResponse(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! List) return const [];

    return data
        .whereType<Map<String, dynamic>>()
        .map(AppPromotion.fromJson)
        .toList();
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
