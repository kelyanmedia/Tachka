import '../../../cart/data/models/money_amount.dart';

class ProductVariant {
  const ProductVariant({
    required this.id,
    required this.volume,
    required this.price,
    required this.stock,
    required this.isDefault,
  });

  final int id;
  final String volume;
  final MoneyAmount price;
  final int stock;
  final bool isDefault;

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      id: _parseId(json['id']),
      volume: _parseVolume(json),
      price: MoneyAmount.fromJson(json['price']),
      stock: _parseId(json['stock']),
      isDefault: json['is_default'] == true,
    );
  }

  static int _parseId(Object? value) {
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String _parseVolume(Map<String, dynamic> json) {
    final value = json['volume'] ?? json['volume_label'] ?? json['size'];
    if (value == null) return '';
    return value.toString().trim();
  }
}
