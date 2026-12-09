class StatusCheckoutArgs {
  const StatusCheckoutArgs({
    required this.tierId,
    required this.tariffId,
    required this.title,
    required this.amount,
    required this.currency,
    required this.paymentMethodCode,
  });

  final int tierId;
  final int tariffId;
  final String title;
  final int amount;
  final String currency;
  final String paymentMethodCode;
}
