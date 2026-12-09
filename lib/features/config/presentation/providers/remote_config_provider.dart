import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../data/config_api.dart';
import '../../data/config_repository.dart';
import '../../data/models/remote_app_config.dart';

final configApiProvider = Provider<ConfigApi>((ref) {
  return ConfigApi(ref.watch(dioProvider));
});

final configRepositoryProvider = Provider<ConfigRepository>((ref) {
  return ConfigRepository(ref.watch(configApiProvider));
});

final remoteConfigProvider = FutureProvider<RemoteAppConfig>((ref) async {
  return ref.read(configRepositoryProvider).fetchConfig();
});
