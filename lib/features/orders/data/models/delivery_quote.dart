import '../../../cart/data/models/money_amount.dart';

class DeliveryQuote {
  const DeliveryQuote({
    required this.quoteId,
    required this.fee,
    required this.isEstimate,
    this.driveMinutes,
    this.routeMeters,
  });

  final String quoteId;
  final int fee;
  final bool isEstimate;

  /// Courier drive time / route length, if the backend passes them on from
  /// Yandex (not in the API yet — read when it appears).
  final int? driveMinutes;
  final int? routeMeters;

  factory DeliveryQuote.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    final fee = data['delivery_fee'];
    return DeliveryQuote(
      quoteId: data['quote_id']?.toString().trim() ?? '',
      fee: fee is Map
          ? MoneyAmount.fromJson(Map<String, dynamic>.from(fee)).amountValue
          : (fee is num ? fee.round() : int.tryParse('$fee') ?? 0),
      isEstimate: data['is_estimate'] == true,
      driveMinutes: _int(data, const [
        'eta_minutes',
        'delivery_eta_minutes',
        'duration_minutes',
        'eta',
      ]),
      routeMeters: _int(data, const ['distance_meters', 'distance']),
    );
  }

  static int? _int(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final value = data[key];
      if (value is num && value > 0) return value.round();
      final parsed = num.tryParse('${value ?? ''}');
      if (parsed != null && parsed > 0) return parsed.round();
    }
    return null;
  }
}
