import '../../../../core/localization/localized_text.dart';
import '../../../cart/data/models/money_amount.dart';
import '../../presentation/models/promo_code.dart';

class PromoDiscountInfo {
  const PromoDiscountInfo({
    required this.typeValue,
    required this.typeLabel,
    required this.value,
    required this.formatted,
  });

  final String typeValue;
  final String typeLabel;
  final String value;
  final String formatted;

  factory PromoDiscountInfo.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const PromoDiscountInfo(
        typeValue: '',
        typeLabel: '',
        value: '',
        formatted: '',
      );
    }

    final type = json['type'];
    var typeValue = '';
    var typeLabel = '';
    if (type is Map<String, dynamic>) {
      typeValue = type['value']?.toString().trim() ?? '';
      typeLabel = type['label']?.toString().trim() ?? '';
    } else if (type != null) {
      typeValue = type.toString().trim();
    }

    return PromoDiscountInfo(
      typeValue: typeValue,
      typeLabel: typeLabel,
      value: json['value']?.toString().trim() ?? '',
      formatted: json['formatted']?.toString().trim() ?? '',
    );
  }
}

class UserPromoCode {
  const UserPromoCode({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.discount,
    required this.minOrderAmount,
    required this.status,
    this.maxUses,
    this.startsAt,
    this.expiresAt,
    this.isUsed = false,
    this.usedOrderNumber,
    this.addedAt,
    this.usedAt,
  });

  final String id;
  final String code;
  final String title;
  final String description;
  final PromoDiscountInfo discount;
  final MoneyAmount minOrderAmount;
  final PromoCodeStatus status;
  final int? maxUses;
  final DateTime? startsAt;
  final DateTime? expiresAt;
  final bool isUsed;
  final String? usedOrderNumber;
  final DateTime? addedAt;
  final DateTime? usedAt;

  PromoCode toPresentation() {
    return PromoCode(
      id: id,
      code: code,
      title: title,
      description: description,
      discountFormatted: discount.formatted.isNotEmpty
          ? discount.formatted
          : discount.value,
      discountTypeLabel: discount.typeLabel,
      minOrderAmount: minOrderAmount.amountValue,
      minOrderFormatted: minOrderAmount.formatted,
      status: status,
      maxUses: maxUses,
      expiresAt: expiresAt,
      usedOrderNumber: usedOrderNumber,
    );
  }

  factory UserPromoCode.fromJson(Map<String, dynamic> json) {
    final expiresAt = _parseDate(json['expires_at'] ?? json['valid_until']);
    final isUsed = _parseBool(json['is_used']);
    final isActive = _parseBool(json['is_active'], defaultValue: true);

    return UserPromoCode(
      id: '${json['id'] ?? ''}'.trim(),
      code: (json['code'] ?? '').toString().trim(),
      title: LocalizedText.fromDynamic(json['title']).resolve(),
      description: LocalizedText.fromDynamic(json['description']).resolve(),
      discount: PromoDiscountInfo.fromJson(
        json['discount'] as Map<String, dynamic>?,
      ),
      minOrderAmount: _parseMoney(json['min_order_amount']),
      maxUses: _parseOptionalInt(json['max_uses']),
      status: _resolveStatus(
        isUsed: isUsed,
        isActive: isActive,
        expiresAt: expiresAt,
      ),
      startsAt: _parseDate(json['starts_at']),
      expiresAt: expiresAt,
      isUsed: isUsed,
      usedOrderNumber: _nullableString(json['used_order_number']),
      addedAt: _parseDate(json['added_at']),
      usedAt: _parseDate(json['used_at']),
    );
  }

  static List<UserPromoCode> listFromResponse(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! List) {
      return const [];
    }

    return data
        .whereType<Map<String, dynamic>>()
        .map(UserPromoCode.fromJson)
        .where((item) => item.id.isNotEmpty || item.code.isNotEmpty)
        .toList(growable: false);
  }

  static int? _parseOptionalInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse(value.toString().trim());
  }

  static MoneyAmount _parseMoney(dynamic value) {
    if (value is Map<String, dynamic>) {
      return MoneyAmount.fromJson(value);
    }
    if (value is num) {
      final amount = value.round().toString();
      return MoneyAmount(amount: amount, currency: 'UZS', formatted: amount);
    }
    if (value is String) {
      final normalized = value.replaceAll(' ', '').replaceAll(',', '.');
      final parsed = double.tryParse(normalized)?.round().toString() ?? '0';
      return MoneyAmount(amount: parsed, currency: 'UZS', formatted: value);
    }
    return const MoneyAmount(amount: '0', currency: 'UZS', formatted: '0');
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    final raw = value.toString().trim();
    if (raw.isEmpty || raw == 'string') return null;
    return DateTime.tryParse(raw)?.toLocal();
  }

  static String? _nullableString(dynamic value) {
    if (value == null) return null;
    final raw = value.toString().trim();
    if (raw.isEmpty || raw == 'string') return null;
    return raw;
  }

  static bool _parseBool(dynamic value, {bool defaultValue = false}) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized.isEmpty || normalized == 'string') {
        return defaultValue;
      }
      return normalized == '1' ||
          normalized == 'true' ||
          normalized == 'yes' ||
          normalized == 'active';
    }
    return defaultValue;
  }

  static PromoCodeStatus _resolveStatus({
    required bool isUsed,
    required bool isActive,
    required DateTime? expiresAt,
  }) {
    if (isUsed) {
      return PromoCodeStatus.used;
    }
    if (!isActive) {
      return PromoCodeStatus.expired;
    }
    if (expiresAt != null && expiresAt.isBefore(DateTime.now())) {
      return PromoCodeStatus.expired;
    }
    return PromoCodeStatus.active;
  }
}
