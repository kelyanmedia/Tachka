class PaymentResultPayload {
  const PaymentResultPayload({
    required this.isSuccess,
    this.orderNumber,
    this.amount,
    this.paymentMethod,
    this.paymentStatus,
    this.date,
    this.paymentId,
    this.orderId,
    this.redirectUrl = '',
    this.provider = '',
    this.accessToken = '',
    this.awaitingConfirmation = false,
  });

  final bool isSuccess;
  final String? orderNumber;
  final int? amount;
  final String? paymentMethod;
  final String? paymentStatus;
  final DateTime? date;
  final int? paymentId;
  final int? orderId;
  final String redirectUrl;
  final String provider;
  final String accessToken;
  final bool awaitingConfirmation;

  factory PaymentResultPayload.success({
    required String orderNumber,
    required int amount,
    required String paymentMethod,
    required DateTime date,
    String? paymentStatus,
  }) {
    return PaymentResultPayload(
      isSuccess: true,
      orderNumber: orderNumber,
      amount: amount,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus,
      date: date,
    );
  }

  factory PaymentResultPayload.pending({
    required String orderNumber,
    required int amount,
    required String paymentMethod,
    required DateTime date,
    required int paymentId,
    required int orderId,
    required String redirectUrl,
    required String provider,
    String accessToken = '',
    String? paymentStatus,
  }) {
    return PaymentResultPayload(
      isSuccess: false,
      awaitingConfirmation: true,
      orderNumber: orderNumber,
      amount: amount,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus,
      date: date,
      paymentId: paymentId,
      orderId: orderId,
      redirectUrl: redirectUrl,
      provider: provider,
      accessToken: accessToken,
    );
  }

  const PaymentResultPayload.failure()
      : isSuccess = false,
        orderNumber = null,
        amount = null,
        paymentMethod = null,
        paymentStatus = null,
        date = null,
        paymentId = null,
        orderId = null,
        redirectUrl = '',
        provider = '',
        accessToken = '',
        awaitingConfirmation = false;

  PaymentResultPayload copyWith({
    bool? isSuccess,
    String? paymentStatus,
    bool? awaitingConfirmation,
    String? paymentMethod,
    int? paymentId,
    String? redirectUrl,
  }) {
    return PaymentResultPayload(
      isSuccess: isSuccess ?? this.isSuccess,
      orderNumber: orderNumber,
      amount: amount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      date: date,
      paymentId: paymentId ?? this.paymentId,
      orderId: orderId,
      redirectUrl: redirectUrl ?? this.redirectUrl,
      provider: provider,
      accessToken: accessToken,
      awaitingConfirmation: awaitingConfirmation ?? this.awaitingConfirmation,
    );
  }
}
