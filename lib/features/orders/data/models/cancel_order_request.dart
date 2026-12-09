class CancelOrderRequest {
  const CancelOrderRequest({
    required this.cancelReason,
  });

  final String cancelReason;

  Map<String, dynamic> toJson() {
    return {
      'cancel_reason': cancelReason,
    };
  }
}
