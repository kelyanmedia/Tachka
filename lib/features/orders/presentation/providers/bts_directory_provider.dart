import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/bts_models.dart';
import 'delivery_methods_provider.dart';

/// Key for one level of the BTS directory:
/// `(language, null, null)` → regions, `(language, region, null)` → districts,
/// `(language, region, city)` → branches.
typedef BtsDirectoryQuery = (String language, String? region, String? city);

final btsDirectoryProvider =
    FutureProvider.family<List<BtsDirectoryItem>, BtsDirectoryQuery>(
  (ref, query) {
    final (language, region, city) = query;
    return ref.read(ordersRepositoryProvider).fetchBtsDirectory(
          regionCode: region,
          cityCode: city,
          language: language,
        );
  },
);
