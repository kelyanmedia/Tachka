import '../../../../core/config/app_config.dart';

class ProductImage {
  const ProductImage({
    required this.path,
    required this.isPrimary,
  });

  final String path;
  final bool isPrimary;

  String get url => _resolveUrl(path);

  factory ProductImage.fromJson(Map<String, dynamic> json) {
    return ProductImage(
      path: json['path']?.toString() ?? '',
      isPrimary: json['is_primary'] == true || json['is_primary'] == 1,
    );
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
