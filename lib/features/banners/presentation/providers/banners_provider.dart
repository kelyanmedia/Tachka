import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../data/banners_api.dart';
import '../../data/banners_repository.dart';
import '../../data/models/app_banner.dart';

final bannersApiProvider = Provider<BannersApi>((ref) {
  return BannersApi(ref.watch(dioProvider));
});

final bannersRepositoryProvider = Provider<BannersRepository>((ref) {
  return BannersRepository(ref.watch(bannersApiProvider));
});

final bannersProvider = FutureProvider<List<AppBanner>>((ref) async {
  try {
    return await ref.read(bannersRepositoryProvider).fetchBanners();
  } catch (_) {
    return const [];
  }
});
