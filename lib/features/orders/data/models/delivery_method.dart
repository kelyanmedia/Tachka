import '../../../cart/data/models/money_amount.dart';

class DeliveryMethod {
  const DeliveryMethod({
    required this.id,
    required this.label,
    required this.fee,
    required this.isPickup,
    this.calculatedAtCheckout = false,
    this.feeIsEstimate = false,
    this.minEtaDays,
    this.maxEtaDays,
    this.etaLabel = '',
    this.etaNote = '',
    this.logoUrl = '',
    this.btsDeliveryTypes = const [],
    this.requiresBranch = false,
  });

  final String id;
  final String label;
  final int fee;
  final bool isPickup;

  /// Yandex: the listed fee is not final. Quote it from the address, like the site.
  final bool calculatedAtCheckout;
  final bool feeIsEstimate;
  final int? minEtaDays;
  final int? maxEtaDays;
  final String etaLabel;
  final String etaNote;
  final String logoUrl;

  /// BTS: `courier` / `branch` options the backend allows.
  final List<String> btsDeliveryTypes;
  final bool requiresBranch;

  bool get isBts => id == 'bts' || btsDeliveryTypes.isNotEmpty;

  bool get hasEta =>
      etaLabel.trim().isNotEmpty || minEtaDays != null || maxEtaDays != null;

  factory DeliveryMethod.fromJson(Map<String, dynamic> json) {
    final id = _parseId(json);
    return DeliveryMethod(
      id: id,
      label: _parseLabel(json),
      fee: _parseFee(json),
      isPickup: _parseIsPickup(json, id),
      calculatedAtCheckout: json['calculated_at_checkout'] == true ||
          (json.containsKey('fee') && json['fee'] == null),
      feeIsEstimate: json['fee_is_estimate'] == true,
      minEtaDays: _parseEtaDays(json, const [
        'min_eta_days',
        'min_days',
        'delivery_days_min',
        'eta_min_days',
      ]),
      maxEtaDays: _parseEtaDays(json, const [
        'max_eta_days',
        'max_days',
        'delivery_days_max',
        'eta_max_days',
      ]),
      etaLabel: _parseText(json, const [
        'eta_label',
        'delivery_dates',
        'delivery_date_label',
        'estimated_delivery_label',
      ]),
      etaNote: _parseText(json, const [
        'eta_note',
        'eta_text',
        'delivery_note',
        'description',
        'subtitle',
      ]),
      logoUrl: _parseText(json, const [
        'logo_url',
        'logo',
        'icon_url',
        'icon',
        'image_url',
        'image',
      ]),
      btsDeliveryTypes: json['bts_delivery_types'] is List
          ? [
              for (final type in json['bts_delivery_types'] as List)
                if (type.toString().trim().isNotEmpty)
                  type.toString().trim().toLowerCase(),
            ]
          : const [],
      requiresBranch: json['requires_branch'] == true,
    );
  }

  static List<DeliveryMethod> listFromResponse(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! List) {
      return const [];
    }

    return data
        .whereType<Map<String, dynamic>>()
        .map(DeliveryMethod.fromJson)
        .where((method) => method.id.isNotEmpty)
        .toList();
  }

  static String _parseId(Map<String, dynamic> json) {
    for (final key in ['code', 'slug', 'value', 'id', 'type']) {
      final value = json[key];
      if (value == null) {
        continue;
      }

      final normalized = value.toString().trim();
      if (normalized.isNotEmpty) {
        return normalized.toLowerCase();
      }
    }

    return '';
  }

  static String _parseLabel(Map<String, dynamic> json) {
    for (final key in ['label', 'name', 'title']) {
      final value = json[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }

    return '';
  }

  static int _parseFee(Map<String, dynamic> json) {
    for (final key in ['fee', 'price', 'cost', 'delivery_fee', 'amount']) {
      final value = json[key];
      if (value is Map) {
        return MoneyAmount.fromJson(
          Map<String, dynamic>.from(value),
        ).amountValue;
      }

      if (value is num) {
        return value.round();
      }

      final parsed = int.tryParse(value?.toString() ?? '');
      if (parsed != null) {
        return parsed;
      }
    }

    return 0;
  }

  static bool _parseIsPickup(Map<String, dynamic> json, String id) {
    for (final key in ['is_pickup', 'pickup', 'requires_address']) {
      final value = json[key];
      if (value is bool) {
        return key == 'requires_address' ? !value : value;
      }

      if (value != null) {
        final normalized = value.toString().trim().toLowerCase();
        if (normalized == 'true' || normalized == '1') {
          return key == 'requires_address' ? false : true;
        }
        if (normalized == 'false' || normalized == '0') {
          return key == 'requires_address' ? true : false;
        }
      }
    }

    final type = json['type']?.toString().trim().toLowerCase() ?? '';
    if (type == 'pickup' || type == 'self_pickup') {
      return true;
    }

    return id == 'pickup';
  }

  static int? _parseEtaDays(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is num) {
        return value.round();
      }

      final parsed = int.tryParse(value?.toString().trim() ?? '');
      if (parsed != null) {
        return parsed;
      }
    }
    return null;
  }

  static String _parseText(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key]?.toString().trim() ?? '';
      if (value.isNotEmpty && value.toLowerCase() != 'null') {
        return value;
      }
    }
    return '';
  }
}
