class CreateOrderRequest {
  const CreateOrderRequest({
    required this.customerName,
    required this.customerPhone,
    required this.customerEmail,
    required this.deliveryMethodCode,
    required this.deliveryAddress,
    this.comment = '',
    this.promocode = '',
    this.paymentMethodCode = '',
    this.storeId,
    this.latitude,
    this.longitude,
    this.deliveryQuoteId,
  });

  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final String deliveryMethodCode;
  final String deliveryAddress;
  final String comment;
  final String promocode;
  final String paymentMethodCode;
  final int? storeId;
  final double? latitude;
  final double? longitude;
  final String? deliveryQuoteId;

  Map<String, dynamic> toJson() {
    final code = promocode.trim();
    final paymentCode = paymentMethodCode.trim();
    return {
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'customer_email': customerEmail,
      'delivery_method_code': deliveryMethodCode,
      'delivery_address': deliveryAddress,
      'comment': comment,
      if (code.isNotEmpty) 'promocode': code,
      if (paymentCode.isNotEmpty) 'payment_method': paymentCode,
      if (storeId != null) 'store_id': storeId,
      if (latitude != null) 'delivery_latitude': latitude,
      if (longitude != null) 'delivery_longitude': longitude,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (deliveryQuoteId != null && deliveryQuoteId!.trim().isNotEmpty)
        'delivery_quote_id': deliveryQuoteId!.trim(),
    };
  }
}
