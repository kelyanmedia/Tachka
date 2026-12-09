import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../data/models/app_promotion.dart';
import '../../data/promotions_api.dart';
import '../../data/promotions_repository.dart';

final promotionsApiProvider = Provider<PromotionsApi>((ref) {
  return PromotionsApi(ref.watch(dioProvider));
});

final promotionsRepositoryProvider = Provider<PromotionsRepository>((ref) {
  return PromotionsRepository(ref.watch(promotionsApiProvider));
});

final promotionsProvider = FutureProvider<List<AppPromotion>>((ref) async {
  return ref.read(promotionsRepositoryProvider).fetchPromotions();
});
