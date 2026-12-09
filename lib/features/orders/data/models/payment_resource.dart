/// `PaymentResource` from `POST /v1/orders/{order}/payment`
/// and `GET /v1/payments/{payment}`.
class AppPayment {
  const AppPayment({
    required this.id,
    required this.orderId,
    required this.providerValue,
    required this.providerLabel,
    required this.statusValue,
    required this.statusLabel,
    required this.redirectUrl,
    required this.isTerminal,
  });

  final int id;
  final int orderId;
  final String providerValue;
  final String providerLabel;
  final String statusValue;
  final String statusLabel;
  final String redirectUrl;
  final bool isTerminal;

  bool get isPaid {
    final value = statusValue.trim().toLowerCase();
    final label = statusLabel.trim().toLowerCase();
    return value == 'paid' || value == 'success' || label == 'оплачен';
  }

  bool get isFailed {
    final value = statusValue.trim().toLowerCase();
    final label = statusLabel.trim().toLowerCase();
    return value == 'failed' ||
        value == 'error' ||
        value == 'refund' ||
        value == 'refunded' ||
        label.contains('ошибка') ||
        label.contains('возврат');
  }

  /// Paid, failed, or still waiting. A terminal unpaid payment is a failure.
  bool get isPending => !isPaid && !isFailed && !isTerminal;

  factory AppPayment.fromResponse(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is Map<String, dynamic>) {
      return AppPayment.fromJson(data);
    }
    if (data is Map) {
      return AppPayment.fromJson(Map<String, dynamic>.from(data));
    }
    return AppPayment.fromJson(json);
  }

  factory AppPayment.fromJson(Map<String, dynamic> json) {
    final provider = _asMap(json['provider']);
    final status = _asMap(json['status']);

    return AppPayment(
      id: _asInt(json['id']),
      orderId: _asInt(json['order_id']),
      providerValue: provider?['value']?.toString() ?? '',
      providerLabel: provider?['label']?.toString() ?? '',
      statusValue: status?['value']?.toString() ?? '',
      statusLabel: status?['label']?.toString() ?? '',
      redirectUrl: json['redirect_url']?.toString().trim() ?? '',
      isTerminal: json['is_terminal'] == true,
    );
  }

  static Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}

bool paymentProviderOpensCheckout(String code) {
  switch (code.trim().toLowerCase()) {
    case 'payme':
    case 'click':
    case 'mock':
    case 'octobank':
      return true;
    default:
      return false;
  }
}
