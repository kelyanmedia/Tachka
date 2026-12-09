import '../../../cart/data/models/money_amount.dart';

class DeliveryQuote {
  const DeliveryQuote({
    required this.quoteId,
    required this.fee,
    required this.isEstimate,
  });

  final String quoteId;
  final int fee;
  final bool isEstimate;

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
    );
  }
}
