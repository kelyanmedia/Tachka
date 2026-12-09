import '../../../../core/config/app_config.dart';
import '../../../../core/json/json_parsers.dart';
import 'money_amount.dart';

class RemoteCartItem {
  const RemoteCartItem({
    required this.id,
    required this.productId,
    required this.productVariantId,
    required this.name,
    required this.volume,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
    required this.image,
    this.slug = '',
  });

  final int id;
  final int productId;
  final int productVariantId;
  final String name;
  final String volume;
  final int quantity;
  final MoneyAmount unitPrice;
  final MoneyAmount lineTotal;
  final String image;
  final String slug;

  String get imageUrl => _resolveUrl(image);

  RemoteCartItem copyWith({
    int? id,
    int? productId,
    int? productVariantId,
    String? name,
    String? volume,
    int? quantity,
    MoneyAmount? unitPrice,
    MoneyAmount? lineTotal,
    String? image,
    String? slug,
  }) {
    return RemoteCartItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productVariantId: productVariantId ?? this.productVariantId,
      name: name ?? this.name,
      volume: volume ?? this.volume,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      lineTotal: lineTotal ?? this.lineTotal,
      image: image ?? this.image,
      slug: slug ?? this.slug,
    );
  }

  factory RemoteCartItem.fromJson(Map<String, dynamic> json) {
    return RemoteCartItem(
      id: JsonParsers.asInt(json['id']),
      productId: JsonParsers.asInt(json['product_id']),
      productVariantId: JsonParsers.asInt(json['product_variant_id']),
      name: JsonParsers.asString(json['name']),
      volume: _parseVolume(json),
      quantity: JsonParsers.asInt(json['quantity']),
      unitPrice: MoneyAmount.fromJson(json['unit_price']),
      lineTotal: MoneyAmount.fromJson(json['line_total']),
      image: JsonParsers.asString(json['image']),
      slug: _parseSlug(json),
    );
  }

  static String _parseSlug(Map<String, dynamic> json) {
    String? read(dynamic value) {
      final text = value?.toString().trim() ?? '';
      if (text.isEmpty || text.toLowerCase() == 'null') return null;
      if (RegExp(r'^\d+$').hasMatch(text)) return null;
      return text;
    }

    for (final key in const ['slug', 'product_slug']) {
      final slug = read(json[key]);
      if (slug != null) return slug;
    }

    final product = json['product'];
    if (product is Map) {
      final slug = read(product['slug']);
      if (slug != null) return slug;
    }

    return '';
  }

  static String _parseVolume(Map<String, dynamic> json) {
    String? asVolume(dynamic value) {
      if (value == null) return null;

      if (value is Map) {
        final map = Map<String, dynamic>.from(value);
        for (final key in const [
          'label',
          'name',
          'value',
          'formatted',
          'ru',
          'uz',
          'en',
        ]) {
          final nested = asVolume(map[key]);
          if (nested != null) return nested;
        }
        return null;
      }

      if (value is num) {
        final amount = value.round();
        return amount > 0 ? '$amount мл' : null;
      }

      final text = value.toString().trim();
      if (text.isEmpty || text.toLowerCase() == 'null') {
        return null;
      }

      if (RegExp(r'^\d+$').hasMatch(text)) {
        return '$text мл';
      }

      return text;
    }

    for (final key in const [
      'volume',
      'volume_label',
      'volume_name',
      'size',
      'capacity',
    ]) {
      final parsed = asVolume(json[key]);
      if (parsed != null) return parsed;
    }

    for (final nestedKey in const [
      'product_variant',
      'variant',
      'product',
    ]) {
      final nested = json[nestedKey];
      if (nested is! Map) continue;

      final map = Map<String, dynamic>.from(nested);
      for (final key in const ['volume', 'volume_label', 'size', 'name']) {
        final parsed = asVolume(map[key]);
        if (parsed != null) return parsed;
      }
    }

    for (final key in const ['volume_ml', 'ml']) {
      final parsed = asVolume(json[key]);
      if (parsed != null) return parsed;
    }

    return '';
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
