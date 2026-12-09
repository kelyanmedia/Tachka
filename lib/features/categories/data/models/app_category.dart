import '../../../../core/localization/localized_text.dart';
import '../../../../core/config/app_config.dart';

class AppCategory {
  const AppCategory({
    required this.id,
    required this.slug,
    required this.name,
    required this.description,
    required this.image,
    required this.isFeatured,
    required this.children,
  });

  final int id;
  final String slug;
  final LocalizedText name;
  final String description;
  final String? image;
  final bool isFeatured;
  final List<AppCategory> children;

  String get routeId => slug.isNotEmpty ? slug : '$id';

  String get imageUrl => _resolveUrl(image);

  factory AppCategory.fromJson(Map<String, dynamic> json) {
    final childrenJson = json['children'];

    return AppCategory(
      id: json['id'] as int? ?? 0,
      slug: json['slug'] as String? ?? '',
      name: LocalizedText.fromCategoryJson(json),
      description: json['description'] as String? ?? '',
      image: _parseImage(json['image']),
      isFeatured: json['is_featured'] as bool? ?? false,
      children: _parseChildren(childrenJson),
    );
  }

  static List<AppCategory> listFromResponse(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! List) return const [];

    return data
        .whereType<Map<String, dynamic>>()
        .map(AppCategory.fromJson)
        .toList();
  }

  static List<AppCategory> flatten(List<AppCategory> categories) {
    final result = <AppCategory>[];

    for (final category in categories) {
      result.add(category);
      if (category.children.isNotEmpty) {
        result.addAll(category.children);
      }
    }

    return result;
  }

  static List<AppCategory> _parseChildren(dynamic childrenJson) {
    if (childrenJson is! List) {
      return const [];
    }

    return childrenJson
        .whereType<Map<String, dynamic>>()
        .map(AppCategory.fromJson)
        .toList();
  }

  static String? _parseImage(dynamic value) {
    if (value == null) {
      return null;
    }

    final image = value.toString().trim();
    return image.isEmpty ? null : image;
  }

  static String _resolveUrl(String? value) {
    final trimmed = value?.trim() ?? '';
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
