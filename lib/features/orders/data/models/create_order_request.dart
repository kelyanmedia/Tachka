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
    this.btsDeliveryType,
    this.btsRegionCode,
    this.btsCityCode,
    this.btsBranchCode,
    this.deliveryAddressToken,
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

  /// BTS: `courier` or `branch`.
  final String? btsDeliveryType;
  final String? btsRegionCode;
  final String? btsCityCode;

  /// BTS branch pickup only.
  final String? btsBranchCode;

  /// BTS courier: token from `GET /addresses/resolve?for_bts=1` (10 min).
  final String? deliveryAddressToken;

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
      if (_filled(btsDeliveryType)) 'bts_delivery_type': btsDeliveryType,
      if (_filled(btsRegionCode)) 'bts_region_code': btsRegionCode,
      if (_filled(btsCityCode)) 'bts_city_code': btsCityCode,
      if (_filled(btsBranchCode)) 'bts_branch_code': btsBranchCode,
      if (_filled(deliveryAddressToken))
        'delivery_address_token': deliveryAddressToken,
    };
  }

  static bool _filled(String? value) => value != null && value.trim().isNotEmpty;
}
