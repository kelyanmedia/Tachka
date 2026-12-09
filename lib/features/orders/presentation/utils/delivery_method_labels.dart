import 'package:easy_localization/easy_localization.dart';

import '../../data/models/delivery_method.dart';

String deliveryMethodLabel(DeliveryMethod method) {
  final direct = method.label.trim();
  if (direct.isNotEmpty) {
    return direct;
  }

  return switch (method.id) {
    'bts' => 'checkout.delivery_bts'.tr(),
    'yandex' => 'checkout.delivery_yandex'.tr(),
    'detail_shop' || 'detailshop' || 'detail-shop' =>
      'checkout.delivery_detail_shop'.tr(),
    'transasia' => 'checkout.delivery_transasia'.tr(),
    'emu' => 'checkout.delivery_emu'.tr(),
    'pickup' => 'checkout.delivery_pickup'.tr(),
    _ => method.id,
  };
}
