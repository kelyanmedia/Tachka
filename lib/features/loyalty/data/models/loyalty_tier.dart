import '../../../cart/data/models/money_amount.dart';
import '../../../user_status/data/models/user_status.dart';
import '../../../../core/json/json_parsers.dart';

class LoyaltyTariff {
  const LoyaltyTariff({
    required this.id,
    required this.period,
    required this.label,
    required this.price,
    required this.isDefault,
  });

  final int id;
  final String period;
  final String label;
  final MoneyAmount price;
  final bool isDefault;

  factory LoyaltyTariff.fromJson(Map<String, dynamic> json) {
    return LoyaltyTariff(
      id: JsonParsers.asInt(json['id']),
      period: JsonParsers.asString(json['period']),
      label: JsonParsers.asString(json['label']),
      price: MoneyAmount.fromJson(json['price']),
      isDefault: JsonParsers.asBool(json['is_default']),
    );
  }
}

class LoyaltyTier {
  const LoyaltyTier({
    required this.id,
    required this.slug,
    required this.name,
    required this.description,
    required this.discountPercent,
    required this.isPurchasable,
    required this.tariffs,
  });

  final int id;
  final String slug;
  final String name;
  final String description;
  final double discountPercent;
  final bool isPurchasable;
  final List<LoyaltyTariff> tariffs;

  UserStatusKind get kind => UserStatusKind.fromCode(slug.isNotEmpty ? slug : name);

  LoyaltyTariff? get defaultTariff {
    for (final tariff in tariffs) {
      if (tariff.isDefault) return tariff;
    }
    return tariffs.isEmpty ? null : tariffs.first;
  }

  factory LoyaltyTier.fromJson(Map<String, dynamic> json) {
    final tariffsJson = json['tariffs'];

    return LoyaltyTier(
      id: JsonParsers.asInt(json['id']),
      slug: JsonParsers.asString(json['slug']),
      name: JsonParsers.asString(json['name']),
      description: JsonParsers.asString(json['description']),
      discountPercent: _parsePercent(json['discount_percent']),
      isPurchasable: JsonParsers.asBool(json['is_purchasable']),
      tariffs: tariffsJson is List
          ? tariffsJson
              .whereType<Map>()
              .map((item) => LoyaltyTariff.fromJson(
                    JsonParsers.asMap(item) ?? const <String, dynamic>{},
                  ))
              .toList(growable: false)
          : const [],
    );
  }

  static List<LoyaltyTier> listFromResponse(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! List) return const [];

    return data
        .whereType<Map<String, dynamic>>()
        .map(LoyaltyTier.fromJson)
        .where((tier) => tier.id > 0 || tier.slug.isNotEmpty || tier.name.isNotEmpty)
        .toList(growable: false);
  }

  static double _parsePercent(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
