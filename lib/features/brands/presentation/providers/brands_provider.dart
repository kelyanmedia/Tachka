import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../data/brands_api.dart';
import '../../data/brands_repository.dart';
import '../../data/models/app_brand.dart';

final brandsApiProvider = Provider<BrandsApi>((ref) {
  return BrandsApi(ref.watch(dioProvider));
});

final brandsRepositoryProvider = Provider<BrandsRepository>((ref) {
  return BrandsRepository(ref.watch(brandsApiProvider));
});

final brandsProvider = FutureProvider<List<AppBrand>>((ref) async {
  return ref.read(brandsRepositoryProvider).fetchBrands();
});
