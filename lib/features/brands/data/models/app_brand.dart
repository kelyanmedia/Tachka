import '../../../../core/config/app_config.dart';
import '../../../../core/localization/localized_text.dart';

class AppBrand {
  const AppBrand({
    required this.id,
    required this.slug,
    required this.name,
    required this.description,
    required this.logo,
    required this.color,
  });

  final int id;
  final String slug;
  final String name;
  final String description;
  final String logo;
  final String color;

  String get logoUrl => _resolveUrl(logo);

  String get routeId => slug.isNotEmpty ? slug : '$id';

  factory AppBrand.fromJson(Map<String, dynamic> json) {
    return AppBrand(
      id: json['id'] as int? ?? int.tryParse('${json['id'] ?? ''}') ?? 0,
      slug: (json['slug'] ?? '').toString().trim(),
      name: LocalizedText.fromDynamic(json['name']).resolve(),
      description: LocalizedText.fromDynamic(json['description']).resolve(),
      logo: (json['logo'] ?? '').toString().trim(),
      color: (json['color'] ?? '').toString().trim(),
    );
  }

  static List<AppBrand> listFromResponse(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! List) return const [];

    return data
        .whereType<Map<String, dynamic>>()
        .map(AppBrand.fromJson)
        .where((brand) => brand.slug.isNotEmpty || brand.id > 0)
        .toList(growable: false);
  }

  static String _resolveUrl(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return trimmed;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final origin = Uri.parse(AppConfig.apiBaseUrl).origin;
    return trimmed.startsWith('/') ? '$origin$trimmed' : '$origin/$trimmed';
  }
}
