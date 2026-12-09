import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../data/models/app_partner.dart';
import '../../data/partners_api.dart';
import '../../data/partners_repository.dart';

final partnersApiProvider = Provider<PartnersApi>((ref) {
  return PartnersApi(ref.watch(dioProvider));
});

final partnersRepositoryProvider = Provider<PartnersRepository>((ref) {
  return PartnersRepository(ref.watch(partnersApiProvider));
});

final partnersProvider = FutureProvider<List<AppPartner>>((ref) async {
  return ref.read(partnersRepositoryProvider).fetchPartners();
});
