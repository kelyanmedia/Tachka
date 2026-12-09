import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../data/loyalty_api.dart';
import '../../data/loyalty_repository.dart';
import '../../data/models/loyalty_status.dart';
import '../../data/models/loyalty_tier.dart';

final loyaltyApiProvider = Provider<LoyaltyApi>((ref) {
  return LoyaltyApi(ref.watch(dioProvider));
});

final loyaltyRepositoryProvider = Provider<LoyaltyRepository>((ref) {
  return LoyaltyRepository(ref.watch(loyaltyApiProvider));
});

final loyaltyTiersProvider = FutureProvider<List<LoyaltyTier>>((ref) async {
  return ref.read(loyaltyRepositoryProvider).fetchTiers();
});

final loyaltyStatusProvider = FutureProvider<LoyaltyStatus?>((ref) async {
  final session = ref.watch(authSessionProvider);
  if (session.isGuest) {
    return null;
  }

  return ref.read(loyaltyRepositoryProvider).fetchStatus();
});
