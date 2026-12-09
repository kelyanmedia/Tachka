import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../data/promo_codes_api.dart';
import '../../data/promo_codes_repository.dart';
import '../models/promo_code.dart';

final promoCodesApiProvider = Provider<PromoCodesApi>((ref) {
  return PromoCodesApi(ref.watch(dioProvider));
});

final promoCodesRepositoryProvider = Provider<PromoCodesRepository>((ref) {
  return PromoCodesRepository(ref.watch(promoCodesApiProvider));
});

final promoCodesProvider = FutureProvider<List<PromoCode>>((ref) async {
  final items = await ref.read(promoCodesRepositoryProvider).fetchPromoCodes();
  return items.map((item) => item.toPresentation()).toList(growable: false);
});

final promoCodeByIdProvider =
    FutureProvider.family<PromoCode?, String>((ref, id) async {
  final promoCodes = await ref.watch(promoCodesProvider.future);
  for (final promoCode in promoCodes) {
    if (promoCode.id == id) {
      return promoCode;
    }
  }

  try {
    final item =
        await ref.read(promoCodesRepositoryProvider).fetchPromoCodeById(id);
    return item.toPresentation();
  } catch (_) {
    return null;
  }
});
