import '../../../../core/json/json_parsers.dart';

class MoneyAmount {
  const MoneyAmount({
    required this.amount,
    required this.currency,
    required this.formatted,
  });

  final String amount;
  final String currency;
  final String formatted;

  int get amountValue {
    final normalized = amount.replaceAll(' ', '').replaceAll(',', '.');
    final parsed = double.tryParse(normalized);
    return parsed?.round() ?? 0;
  }

  factory MoneyAmount.fromJson(Object? raw) {
    if (raw == null) {
      return const MoneyAmount(amount: '0', currency: 'UZS', formatted: '0');
    }

    if (raw is num || raw is String) {
      final amount = JsonParsers.asString(raw, fallback: '0');
      return MoneyAmount(amount: amount, currency: 'UZS', formatted: amount);
    }

    final json = JsonParsers.asMap(raw);
    if (json == null) {
      return const MoneyAmount(amount: '0', currency: 'UZS', formatted: '0');
    }

    return MoneyAmount(
      amount: JsonParsers.asString(json['amount'], fallback: '0'),
      currency: JsonParsers.asString(json['currency'], fallback: 'UZS'),
      formatted: JsonParsers.asString(json['formatted'], fallback: '0'),
    );
  }
}
