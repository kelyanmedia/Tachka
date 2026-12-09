import '../../../../core/config/app_config.dart';
import '../../../profile/presentation/models/order.dart';
import '../../../profile/presentation/models/order_line_item.dart';
import '../../data/models/create_order_result.dart';

Order mapCreatedOrderToProfileOrder(CreatedOrder order) {
  final orderNumber = order.orderNumber.trim().isNotEmpty
      ? order.orderNumber.trim()
      : '${order.id}';

  return Order(
    id: orderNumber,
    apiId: order.id,
    number: orderNumber,
    date: order.createdAtDate ?? DateTime.now(),
    deliveryMethod: _mapDeliveryMethod(order.deliveryMethodCode),
    deliveryLabel: order.deliveryMethodLabel.trim().isEmpty
        ? null
        : order.deliveryMethodLabel.trim(),
    amount: order.totals.grandTotal.amountValue,
    status: _mapStatus(
      order.status.value,
      label: order.status.label,
    ),
    statusValue: order.status.value,
    statusLabel:
        order.status.label.isNotEmpty ? order.status.label : null,
    items: order.items.map(_mapLineItem).toList(growable: false),
  );
}

OrderDeliveryMethod _mapDeliveryMethod(String code) {
  return switch (code.trim().toLowerCase()) {
    'pickup' => OrderDeliveryMethod.pickup,
    'bts' => OrderDeliveryMethod.bts,
    'yandex' => OrderDeliveryMethod.yandex,
    'detail_shop' || 'detailshop' || 'detail-shop' =>
      OrderDeliveryMethod.detailShop,
    'transasia' => OrderDeliveryMethod.transasia,
    'emu' => OrderDeliveryMethod.emu,
    _ => OrderDeliveryMethod.other,
  };
}

OrderStatus _mapStatus(String value, {String? label}) {
  final raw = '${value.trim()} ${label?.trim() ?? ''}'.toLowerCase();

  if (raw.contains('cancel') ||
      raw.contains('отмен') ||
      raw.contains('bekor')) {
    return OrderStatus.cancelled;
  }

  if (raw.contains('deliver') ||
      raw.contains('complet') ||
      raw.contains('done') ||
      raw.contains('success') ||
      raw.contains('доставлен') ||
      raw.contains('выполнен') ||
      raw.contains('yetkazilgan')) {
    return OrderStatus.delivered;
  }

  return switch (value.trim().toLowerCase()) {
    'pending' ||
    'new' ||
    'processing' ||
    'in_progress' ||
    'confirmed' ||
    'paid' ||
    'shipped' =>
      OrderStatus.inProgress,
    _ => OrderStatus.inProgress,
  };
}

OrderLineItem _mapLineItem(CreatedOrderItem item) {
  final productSlug = item.productSlug.trim();

  return OrderLineItem(
    title: item.productName,
    subtitle: item.volumeLabel,
    imagePath: _resolveImage(item.image),
    volumeMl: _parseVolumeMl(item.volumeLabel),
    quantity: item.quantity,
    unitPrice: item.unitPrice.amountValue,
    productId: item.productId > 0 ? item.productId : null,
    productVariantId:
        item.productVariantId > 0 ? item.productVariantId : null,
    productSlug: productSlug.isNotEmpty ? productSlug : null,
  );
}

int _parseVolumeMl(String value) {
  final parsed = int.tryParse(value.replaceAll(RegExp(r'[^0-9]'), ''));
  return parsed != null && parsed > 0 ? parsed : 0;
}

String _resolveImage(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    return '';
  }

  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
    return trimmed;
  }

  if (trimmed.startsWith('/')) {
    return '${Uri.parse(AppConfig.apiBaseUrl).origin}$trimmed';
  }

  return '';
}
