import '../../../../core/config/app_config.dart';

class AppBanner {
  const AppBanner({
    required this.title,
    required this.subtitle,
    required this.image,
    required this.mobileImage,
    required this.primaryCtaUrl,
    required this.secondaryCtaUrl,
  });

  final String title;
  final String subtitle;
  final String image;
  final String mobileImage;
  final String primaryCtaUrl;
  final String secondaryCtaUrl;

  String get imageUrl => _resolveUrl(
        mobileImage.isNotEmpty ? mobileImage : image,
      );

  String get ctaUrl {
    final primary = primaryCtaUrl.trim();
    if (primary.isNotEmpty) return primary;
    return secondaryCtaUrl.trim();
  }

  bool get isLocalAsset => image.startsWith('assets/');

  bool get hasTextOverlay => title.isNotEmpty || subtitle.isNotEmpty;

  factory AppBanner.fromJson(Map<String, dynamic> json) {
    return AppBanner(
      title: _string(json['title']),
      subtitle: _string(json['subtitle']),
      image: _string(json['image']),
      mobileImage: _string(json['mobile_image']),
      primaryCtaUrl: _string(
        json['primary_cta_url'] ?? json['cta_url'] ?? json['url'],
      ),
      secondaryCtaUrl: _string(json['secondary_cta_url']),
    );
  }

  static String _string(Object? value) {
    if (value == null) return '';
    final text = value.toString().trim();
    if (text.isEmpty || text == 'null') return '';
    return text;
  }

  static List<AppBanner> listFromResponse(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! List) return const [];

    return data
        .whereType<Map<String, dynamic>>()
        .map(AppBanner.fromJson)
        .toList();
  }

  static String _resolveUrl(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return trimmed;
    }
    if (trimmed.startsWith('assets/')) {
      return trimmed;
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    final origin = Uri.parse(AppConfig.apiBaseUrl).origin;
    return trimmed.startsWith('/') ? '$origin$trimmed' : '$origin/$trimmed';
  }
}
