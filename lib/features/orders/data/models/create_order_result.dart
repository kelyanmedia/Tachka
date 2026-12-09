import '../../../cart/data/models/money_amount.dart';

class CreateOrderResult {
  const CreateOrderResult({
    required this.order,
    required this.message,
  });

  final CreatedOrder order;
  final String message;

  factory CreateOrderResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'];

    return CreateOrderResult(
      order: data is Map<String, dynamic>
          ? CreatedOrder.fromJson(data)
          : const CreatedOrder(),
      message: json['message']?.toString() ?? '',
    );
  }
}

class CreatedOrder {
  const CreatedOrder({
    this.id = 0,
    this.orderNumber = '',
    this.status = const OrderStatusInfo(),
    this.paymentStatus = const OrderStatusInfo(),
    this.paymentMethod = '',
    this.deliveryMethodCode = '',
    this.deliveryMethodLabel = '',
    this.deliveryAddress = '',
    this.comment = '',
    this.customer = const OrderCustomer(),
    this.totals = const OrderTotals(),
    this.createdAt = '',
    this.arrivalDate = '',
    this.etaMinutes,
    this.etaLabel = '',
    this.route = const [],
    this.courierLocation,
    this.trackingNumber = '',
    this.items = const [],
    this.tracking = const [],
    this.accessToken = '',
  });

  final int id;
  final String orderNumber;
  final OrderStatusInfo status;
  final OrderStatusInfo paymentStatus;
  final String paymentMethod;
  final String deliveryMethodCode;
  final String deliveryMethodLabel;
  final String deliveryAddress;
  final String comment;
  final OrderCustomer customer;
  final OrderTotals totals;
  final String createdAt;
  /// Expected arrival / delivery date from API when available.
  final String arrivalDate;
  final int? etaMinutes;
  final String etaLabel;
  final List<OrderMapPoint> route;
  final OrderMapPoint? courierLocation;
  final String trackingNumber;
  final List<CreatedOrderItem> items;
  final List<OrderTrackingStep> tracking;
  final String accessToken;

  DateTime? get createdAtDate => DateTime.tryParse(createdAt)?.toLocal();

  DateTime? get arrivalAtDate => DateTime.tryParse(arrivalDate)?.toLocal();

  factory CreatedOrder.fromJson(Map<String, dynamic> json) {
    final shipment = _asMap(
      json['delivery'] ?? json['shipment'] ?? json['bts'] ?? json['yandex'],
    );
    final items = json['items'];
    final tracking = _firstList([
      json['delivery_tracking'],
      json['tracking'],
    ]);

    return CreatedOrder(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      orderNumber: json['order_number']?.toString() ?? '',
      status: OrderStatusInfo.fromAny(json['status']),
      paymentStatus: OrderStatusInfo.fromAny(json['payment_status']),
      paymentMethod: json['payment_method']?.toString() ?? '',
      deliveryMethodCode: _deliveryMethodCode(json),
      deliveryMethodLabel: _deliveryMethodLabel(json),
      deliveryAddress: json['delivery_address']?.toString() ?? '',
      comment: json['comment']?.toString() ?? '',
      customer: OrderCustomer.fromJson(
        json['customer'] as Map<String, dynamic>?,
      ),
      totals: OrderTotals.fromJson(
        json['totals'] as Map<String, dynamic>?,
      ),
      createdAt: json['created_at']?.toString() ?? '',
      arrivalDate: _firstNonEmpty([
        json['arrival_date'],
        json['arrival_at'],
        json['estimated_arrival_at'],
        json['estimated_delivery_at'],
        json['delivery_date'],
        json['expected_delivery_at'],
        shipment?['arrival_date'],
        shipment?['arrival_at'],
        shipment?['estimated_arrival_at'],
        shipment?['eta_at'],
      ]),
      etaMinutes: _parseEtaMinutes(json) ??
          (shipment == null ? null : _parseEtaMinutes(shipment)),
      etaLabel: _firstNonEmpty([
        json['eta_label'],
        json['eta_text'],
        if (json['eta'] is String &&
            int.tryParse('${json['eta']}'.trim()) == null)
          json['eta'],
        shipment?['eta_label'],
        shipment?['eta_text'],
      ]),
      route: OrderMapPoint.listFrom(
        _firstList([
          json['route'],
          json['tracking_route'],
          shipment?['route'],
          shipment?['tracking_route'],
          shipment?['path'],
        ]),
      ),
      courierLocation: OrderMapPoint.fromAny(
        json['courier_location'] ??
            json['courier'] ??
            json['current_location'] ??
            shipment?['courier_location'] ??
            shipment?['courier'] ??
            shipment?['current_location'] ??
            shipment?['position'],
      ),
      trackingNumber: _firstNonEmpty([
        json['tracking_number'],
        json['track_number'],
        json['waybill'],
        json['bts_tracking_number'],
        shipment?['tracking_number'],
        shipment?['track_number'],
        shipment?['waybill'],
        shipment?['number'],
      ]),
      items: items is List
          ? items
              .whereType<Map<String, dynamic>>()
              .map(CreatedOrderItem.fromJson)
              .toList()
          : const [],
      tracking: [
        for (final step in tracking)
          if (step is Map<String, dynamic>)
            OrderTrackingStep.fromJson(step)
          else if (step is Map)
            OrderTrackingStep.fromJson(Map<String, dynamic>.from(step)),
      ],
      accessToken: json['access_token']?.toString() ?? '',
    );
  }

  static Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  static String _deliveryMethodCode(Map<String, dynamic> json) {
    final direct = json['delivery_method_code']?.toString().trim() ?? '';
    if (direct.isNotEmpty) return direct;

    final method = json['delivery_method'];
    if (method is String && method.trim().isNotEmpty) return method.trim();

    final map = _asMap(method);
    if (map == null) return '';
    for (final key in ['code', 'value', 'slug', 'id']) {
      final value = map[key]?.toString().trim() ?? '';
      if (value.isNotEmpty && value.toLowerCase() != 'null') return value;
    }
    return '';
  }

  static String _deliveryMethodLabel(Map<String, dynamic> json) {
    final map = _asMap(json['delivery_method']);
    if (map != null) {
      for (final key in ['label', 'name', 'title']) {
        final value = map[key]?.toString().trim() ?? '';
        if (value.isNotEmpty && value.toLowerCase() != 'null') return value;
      }
    }

    final direct = json['delivery_method_label']?.toString().trim() ?? '';
    if (direct.isNotEmpty && direct.toLowerCase() != 'null') return direct;
    return '';
  }

  static List<dynamic> _firstList(List<Object?> values) {
    for (final value in values) {
      if (value is List && value.isNotEmpty) return value;
    }
    return const [];
  }

  static String _firstNonEmpty(List<Object?> values) {
    for (final value in values) {
      final text = value?.toString().trim() ?? '';
      if (text.isNotEmpty && text.toLowerCase() != 'null') {
        return text;
      }
    }
    return '';
  }

  static int? _parseEtaMinutes(Map<String, dynamic> json) {
    for (final key in const [
      'eta_minutes',
      'eta_min',
      'estimated_minutes',
      'eta',
    ]) {
      final value = json[key];
      if (value is int && value > 0) return value;
      final parsed = int.tryParse(value?.toString() ?? '');
      if (parsed != null && parsed > 0) return parsed;
    }
    return null;
  }
}

class OrderMapPoint {
  const OrderMapPoint({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;

  bool get isValid => latitude != 0 || longitude != 0;

  static OrderMapPoint? fromAny(Object? value) {
    if (value is! Map) return null;
    final json = Map<String, dynamic>.from(value);
    final latitude = _parseCoordinate(
      json['latitude'] ?? json['lat'],
    );
    final longitude = _parseCoordinate(
      json['longitude'] ?? json['lng'] ?? json['lon'],
    );
    if (latitude == 0 && longitude == 0) return null;
    return OrderMapPoint(latitude: latitude, longitude: longitude);
  }

  static List<OrderMapPoint> listFrom(Object? value) {
    if (value is! List) return const [];
    return value
        .map(fromAny)
        .whereType<OrderMapPoint>()
        .where((point) => point.isValid)
        .toList(growable: false);
  }

  static double _parseCoordinate(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString().trim() ?? '') ?? 0;
  }
}

class OrderStatusInfo {
  const OrderStatusInfo({
    this.value = '',
    this.label = '',
  });

  final String value;
  final String label;

  factory OrderStatusInfo.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const OrderStatusInfo();
    }

    return OrderStatusInfo(
      value: json['value']?.toString() ?? json['code']?.toString() ?? '',
      label: json['label']?.toString() ?? json['name']?.toString() ?? '',
    );
  }

  factory OrderStatusInfo.fromAny(Object? value) {
    if (value is Map<String, dynamic>) return OrderStatusInfo.fromJson(value);
    if (value is Map) {
      return OrderStatusInfo.fromJson(Map<String, dynamic>.from(value));
    }
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty || text.toLowerCase() == 'null') {
      return const OrderStatusInfo();
    }
    return OrderStatusInfo(value: text, label: text);
  }
}

class OrderCustomer {
  const OrderCustomer({
    this.name = '',
    this.phone = '',
    this.email = '',
  });

  final String name;
  final String phone;
  final String email;

  factory OrderCustomer.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const OrderCustomer();
    }

    return OrderCustomer(
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }
}

class OrderTotals {
  const OrderTotals({
    this.itemsTotal = const MoneyAmount(amount: '0', currency: 'UZS', formatted: '0'),
    this.discountTotal = const MoneyAmount(amount: '0', currency: 'UZS', formatted: '0'),
    this.deliveryFee = const MoneyAmount(amount: '0', currency: 'UZS', formatted: '0'),
    this.grandTotal = const MoneyAmount(amount: '0', currency: 'UZS', formatted: '0'),
  });

  final MoneyAmount itemsTotal;
  final MoneyAmount discountTotal;
  final MoneyAmount deliveryFee;
  final MoneyAmount grandTotal;

  factory OrderTotals.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const OrderTotals();
    }

    return OrderTotals(
      itemsTotal: MoneyAmount.fromJson(
        json['items_total'] as Map<String, dynamic>?,
      ),
      discountTotal: MoneyAmount.fromJson(
        json['discount_total'] as Map<String, dynamic>?,
      ),
      deliveryFee: MoneyAmount.fromJson(
        json['delivery_fee'] as Map<String, dynamic>?,
      ),
      grandTotal: MoneyAmount.fromJson(
        json['grand_total'] as Map<String, dynamic>?,
      ),
    );
  }
}

class CreatedOrderItem {
  const CreatedOrderItem({
    this.productId = 0,
    this.productVariantId = 0,
    this.productSlug = '',
    this.productName = '',
    this.volumeLabel = '',
    this.quantity = 0,
    this.unitPrice = const MoneyAmount(amount: '0', currency: 'UZS', formatted: '0'),
    this.lineTotal = const MoneyAmount(amount: '0', currency: 'UZS', formatted: '0'),
    this.image = '',
  });

  final int productId;
  final int productVariantId;
  final String productSlug;
  final String productName;
  final String volumeLabel;
  final int quantity;
  final MoneyAmount unitPrice;
  final MoneyAmount lineTotal;
  final String image;

  factory CreatedOrderItem.fromJson(Map<String, dynamic> json) {
    final productMap = _asStringKeyMap(json['product']);

    final productId = _firstPositiveInt([
      json['product_id'],
      productMap?['id'],
    ]);
    final productVariantId = _firstPositiveInt([
      json['product_variant_id'],
      json['variant_id'],
      productMap?['variant_id'],
    ]);
    final productSlug = _firstNonEmpty([
      json['product_slug'],
      json['slug'],
      productMap?['slug'],
    ]);
    final productName = _firstNonEmpty([
      json['product_name'],
      json['name'],
      productMap?['name'],
      productMap?['title'],
    ]);
    final volumeLabel = _firstNonEmpty([
      json['volume_label'],
      json['volume'],
      productMap?['volume_label'],
    ]);
    final image = _firstNonEmpty([
      json['image'],
      productMap?['image'],
    ]);

    return CreatedOrderItem(
      productId: productId,
      productVariantId: productVariantId,
      productSlug: productSlug,
      productName: productName,
      volumeLabel: volumeLabel,
      quantity: _parseInt(json['quantity']),
      unitPrice: MoneyAmount.fromJson(
        json['unit_price'] as Map<String, dynamic>?,
      ),
      lineTotal: MoneyAmount.fromJson(
        json['line_total'] as Map<String, dynamic>?,
      ),
      image: image,
    );
  }

  static Map<String, dynamic>? _asStringKeyMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  static String _firstNonEmpty(List<Object?> values) {
    for (final value in values) {
      final text = value?.toString().trim() ?? '';
      if (text.isNotEmpty && text.toLowerCase() != 'null') {
        return text;
      }
    }
    return '';
  }

  static int _firstPositiveInt(List<Object?> values) {
    for (final value in values) {
      final parsed = _parseInt(value);
      if (parsed > 0) return parsed;
    }
    return 0;
  }

  static int _parseInt(Object? value) {
    if (value is int) {
      return value;
    }
    return int.tryParse('$value') ?? 0;
  }
}

class OrderTrackingStep {
  const OrderTrackingStep({
    this.status = '',
    this.title = '',
    this.icon = '',
    this.isActive = false,
    this.reachedAt = '',
  });

  final String status;
  final String title;
  final String icon;
  final bool isActive;
  final String reachedAt;

  factory OrderTrackingStep.fromJson(Map<String, dynamic> json) {
    return OrderTrackingStep(
      status: json['status']?.toString() ?? json['code']?.toString() ?? '',
      title: json['title']?.toString() ??
          json['label']?.toString() ??
          json['name']?.toString() ??
          '',
      icon: json['icon']?.toString() ?? '',
      isActive: json['is_active'] == true ||
          json['is_active'] == 1 ||
          json['is_active'] == 'true' ||
          json['current'] == true ||
          json['is_current'] == true,
      reachedAt: json['reached_at']?.toString() ??
          json['completed_at']?.toString() ??
          json['date']?.toString() ??
          '',
    );
  }
}
