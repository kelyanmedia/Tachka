import '../../../../core/config/app_config.dart';
import '../../../../core/json/json_parsers.dart';
import '../../../../core/localization/localized_text.dart';
import '../../../cart/data/models/money_amount.dart';
import 'product_image.dart';
import 'product_variant.dart';
import 'product_video.dart';

class ProductBrandRef {
  const ProductBrandRef({
    required this.id,
    required this.slug,
    required this.name,
  });

  final int id;
  final String slug;
  final String name;

  factory ProductBrandRef.fromJson(Object? raw) {
    final json = JsonParsers.asMap(raw);
    if (json == null) {
      return const ProductBrandRef(id: 0, slug: '', name: '');
    }

    return ProductBrandRef(
      id: JsonParsers.asInt(json['id']),
      slug: JsonParsers.asString(json['slug']),
      name: LocalizedText.fromDynamic(json['name']).resolve(),
    );
  }
}

class ProductCategoryRef {
  const ProductCategoryRef({
    required this.id,
    required this.slug,
    required this.name,
  });

  final int id;
  final String slug;
  final String name;

  factory ProductCategoryRef.fromJson(Object? raw) {
    final json = JsonParsers.asMap(raw);
    if (json == null) {
      return const ProductCategoryRef(id: 0, slug: '', name: '');
    }

    return ProductCategoryRef(
      id: JsonParsers.asInt(json['id']),
      slug: JsonParsers.asString(json['slug']),
      name: LocalizedText.fromDynamic(json['name']).resolve(),
    );
  }
}

class ProductAvailability {
  const ProductAvailability({
    required this.value,
    required this.label,
    this.stock,
  });

  final String value;
  final String label;
  final int? stock;

  factory ProductAvailability.fromJson(Object? raw) {
    if (raw is bool) {
      return ProductAvailability(
        value: raw ? 'in_stock' : 'out_of_stock',
        label: '',
      );
    }
    if (raw is String) {
      final value = raw.trim();
      return ProductAvailability(value: value, label: value);
    }

    final json = JsonParsers.asMap(raw);
    if (json == null) {
      return const ProductAvailability(value: '', label: '');
    }

    return ProductAvailability(
      value: JsonParsers.asString(
        json['value'] ?? json['code'] ?? json['status'] ?? json['key'],
      ),
      label: JsonParsers.asString(
        json['label'] ?? json['name'] ?? json['title'],
      ),
      stock: json.containsKey('stock') && json['stock'] != null
          ? JsonParsers.asInt(json['stock'])
          : null,
    );
  }
}

class ProductSpecification {
  const ProductSpecification({
    required this.name,
    required this.value,
  });

  final String name;
  final String value;

  factory ProductSpecification.fromJson(Map<String, dynamic> json) {
    final rawValue = json['value'] ?? json['text'] ?? json['content'];
    final value = rawValue is List
        ? rawValue.map((item) => item.toString().trim()).where((item) => item.isNotEmpty).join(', ')
        : JsonParsers.asString(rawValue);
    return ProductSpecification(
      name: JsonParsers.asString(
        json['name'] ?? json['title'] ?? json['label'] ?? json['key'],
      ),
      value: value,
    );
  }
}

class AppProduct {
  const AppProduct({
    required this.id,
    required this.slug,
    required this.name,
    required this.subtitle,
    required this.shortDescription,
    required this.price,
    required this.oldPrice,
    required this.image,
    required this.availability,
    required this.rating,
    required this.reviewsCount,
    required this.isBestseller,
    required this.isNew,
    required this.isRecommended,
    required this.isOnPromo,
    required this.category,
    required this.brand,
    required this.description,
    required this.variants,
    required this.images,
    required this.specifications,
    this.videos = const [],
    this.howToApply = '',
    this.silverPrice,
    this.goldPrice,
    this.purchasedCount = 0,
    this.stock,
  });

  final int id;
  final String slug;
  final LocalizedText name;
  final String subtitle;
  final String shortDescription;
  final MoneyAmount price;
  final MoneyAmount oldPrice;
  final String? image;
  final ProductAvailability availability;
  final double rating;
  final int reviewsCount;
  final bool isBestseller;
  final bool isNew;
  final bool isRecommended;
  final bool isOnPromo;
  final ProductCategoryRef category;
  final ProductBrandRef brand;
  final String description;
  final List<ProductVariant> variants;
  final List<ProductImage> images;
  final List<ProductSpecification> specifications;
  final List<ProductVideo> videos;
  final String howToApply;
  final int? silverPrice;
  final int? goldPrice;
  final int purchasedCount;
  final int? stock;

  String get routeId => slug.isNotEmpty ? slug : '$id';

  String get imageUrl => _resolveUrl(image);

  List<String> get imageUrls {
    final urls = <String>[];
    final sortedImages = [...images]
      ..sort((a, b) {
        if (a.isPrimary == b.isPrimary) return 0;
        return a.isPrimary ? -1 : 1;
      });

    for (final item in sortedImages) {
      if (item.url.isNotEmpty && !urls.contains(item.url)) {
        urls.add(item.url);
      }
    }

    if (urls.isEmpty && imageUrl.isNotEmpty) {
      urls.add(imageUrl);
    }

    return urls;
  }

  factory AppProduct.fromJson(Map<String, dynamic> json) {
    final variantsJson = json['variants'];
    final imagesJson = json['images'];
    final specificationsJson = json['specifications'];
    final availability = _parseAvailability(json);

    return AppProduct(
      id: JsonParsers.asInt(json['id']),
      slug: JsonParsers.asString(json['slug']),
      name: LocalizedText.fromCategoryJson(json),
      subtitle: JsonParsers.asString(json['subtitle']),
      shortDescription: JsonParsers.asString(json['short_description']),
      price: MoneyAmount.fromJson(json['price']),
      oldPrice: MoneyAmount.fromJson(json['old_price']),
      image: _parseImage(json['image']),
      availability: availability,
      rating: JsonParsers.asDouble(json['rating']),
      reviewsCount: JsonParsers.asInt(json['reviews_count']),
      isBestseller: JsonParsers.asBool(json['is_bestseller']),
      isNew: JsonParsers.asBool(json['is_new']),
      isRecommended: JsonParsers.asBool(json['is_recommended']),
      isOnPromo: JsonParsers.asBool(json['is_on_promo']),
      category: ProductCategoryRef.fromJson(json['category']),
      brand: ProductBrandRef.fromJson(json['brand']),
      description: JsonParsers.asString(json['description']),
      variants: variantsJson is List
          ? variantsJson
              .whereType<Map>()
              .map((item) => ProductVariant.fromJson(
                    JsonParsers.asMap(item) ?? const <String, dynamic>{},
                  ))
              .toList()
          : const [],
      images: imagesJson is List
          ? imagesJson
              .whereType<Map>()
              .map((item) => ProductImage.fromJson(
                    JsonParsers.asMap(item) ?? const <String, dynamic>{},
                  ))
              .toList()
          : const [],
      specifications: _parseSpecifications(
        specificationsJson ??
            json['attributes'] ??
            json['characteristics'] ??
            json['specs'],
      ),
      videos: ProductVideo.fromProductJson(json),
      howToApply: _readHowTo(json, specificationsJson),
      silverPrice: _readTierAmount(json, const [
        'silver_price',
        'price_silver',
      ]),
      goldPrice: _readTierAmount(json, const [
        'gold_price',
        'price_gold',
      ]),
      purchasedCount: _readInt(json, const [
        'purchased_count',
        'buyers_count',
        'sold_count',
        'orders_count',
      ]),
      stock: _readOptionalInt(json, const [
            'stock',
            'quantity',
            'qty',
            'available_count',
            'available',
          ]) ??
          availability.stock,
    );
  }

  static String _readHowTo(Map<String, dynamic> json, Object? specificationsJson) {
    for (final key in const [
      'how_to',
      'how_to_apply',
      'usage',
      'usage_instructions',
      'application_instructions',
    ]) {
      final text = JsonParsers.asString(json[key]);
      if (text.isNotEmpty) return text;
    }

    if (specificationsJson is List) {
      for (final item in specificationsJson.whereType<Map>()) {
        final spec = ProductSpecification.fromJson(
          JsonParsers.asMap(item) ?? const <String, dynamic>{},
        );
        final name = spec.name.toLowerCase();
        if (name.contains('нанесен') ||
            name.contains('применен') ||
            name.contains('how to') ||
            name.contains('qo‘ll') ||
            name.contains('qoll') ||
            name == 'usage' ||
            name == 'application') {
          if (spec.value.isNotEmpty) return spec.value;
        }
      }
    }

    return '';
  }

  static int? _readTierAmount(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is Map<String, dynamic>) {
        final amount = MoneyAmount.fromJson(value).amountValue;
        if (amount > 0) return amount;
      }
      if (value is num) {
        return value.round();
      }
      if (value is String) {
        final parsed = num.tryParse(value.replaceAll(' ', ''));
        if (parsed != null) return parsed.round();
      }
    }

    final nested = json['tier_prices'] ?? json['status_prices'] ?? json['prices'];
    if (nested is Map<String, dynamic>) {
      for (final key in keys) {
        final shortKey = key.replaceAll('price_', '').replaceAll('_price', '');
        final value = nested[key] ?? nested[shortKey];
        if (value is Map<String, dynamic>) {
          final amount = MoneyAmount.fromJson(value).amountValue;
          if (amount > 0) return amount;
        }
        if (value is num) return value.round();
      }
    }

    return null;
  }

  static List<ProductSpecification> _parseSpecifications(Object? raw) {
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map(
            (item) => ProductSpecification.fromJson(
              JsonParsers.asMap(item) ?? const <String, dynamic>{},
            ),
          )
          .where((item) => item.name.trim().isNotEmpty && item.value.trim().isNotEmpty)
          .toList();
    }
    if (raw is Map) {
      return raw.entries
          .map((entry) {
            final value = entry.value;
            if (value is Map) {
              final map = JsonParsers.asMap(value) ?? const <String, dynamic>{};
              return ProductSpecification.fromJson({
                ...map,
                'name': map['name'] ?? map['title'] ?? map['label'] ?? entry.key,
              });
            }
            return ProductSpecification(
              name: entry.key.toString(),
              value: value?.toString() ?? '',
            );
          })
          .where((item) => item.name.trim().isNotEmpty && item.value.trim().isNotEmpty)
          .toList();
    }
    return const [];
  }

  static ProductAvailability _parseAvailability(Map<String, dynamic> json) {
    final fromField = ProductAvailability.fromJson(json['availability']);
    if (fromField.value.isNotEmpty || fromField.label.isNotEmpty) {
      return fromField;
    }
    if (json.containsKey('in_stock')) {
      return ProductAvailability.fromJson(json['in_stock']);
    }
    return fromField;
  }

  static int? _readOptionalInt(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      if (!json.containsKey(key) || json[key] == null) continue;
      final value = json[key];
      if (value is int) return value;
      if (value is num) return value.round();
      if (value is String) {
        final parsed = int.tryParse(value.trim());
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  static int _readInt(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is int) return value;
      if (value is num) return value.round();
      if (value is String) {
        final parsed = int.tryParse(value);
        if (parsed != null) return parsed;
      }
    }
    return 0;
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
