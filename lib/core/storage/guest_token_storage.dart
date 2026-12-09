import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _guestTokenKey = 'guest_token';

final guestTokenStorageProvider = Provider<GuestTokenStorage>((ref) {
  return GuestTokenStorage(const FlutterSecureStorage());
});

class GuestTokenStorage {
  GuestTokenStorage(this._storage);

  final FlutterSecureStorage _storage;

  String? _guestToken;
  bool _loaded = false;

  Future<String?> readGuestToken() async {
    if (_loaded) return _guestToken;
    _guestToken = await _storage.read(key: _guestTokenKey);
    _loaded = true;
    return _guestToken;
  }

  Future<void> writeGuestToken(String token) {
    _guestToken = token;
    _loaded = true;
    return _storage.write(key: _guestTokenKey, value: token);
  }

  Future<void> clear() async {
    _guestToken = null;
    _loaded = true;
    await _storage.delete(key: _guestTokenKey);
  }
}
