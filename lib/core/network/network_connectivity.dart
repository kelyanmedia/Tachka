import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final connectivityProvider = Provider<Connectivity>((ref) {
  return Connectivity();
});

/// True when the device reports at least one non-none network path.
Future<bool> hasNetworkConnection(Connectivity connectivity) async {
  try {
    final results = await connectivity.checkConnectivity();
    if (results.isEmpty) return false;
    return results.any((result) => result != ConnectivityResult.none);
  } catch (_) {
    // If we cannot check, assume offline so startup can continue as guest.
    return false;
  }
}

final hasNetworkConnectionProvider = FutureProvider<bool>((ref) async {
  return hasNetworkConnection(ref.watch(connectivityProvider));
});
