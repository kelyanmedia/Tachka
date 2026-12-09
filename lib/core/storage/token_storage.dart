import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _accessTokenKey = 'access_token';
const _cachedUserNameKey = 'cached_user_name';

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage(const FlutterSecureStorage());
});

class TokenStorage {
  TokenStorage(this._storage);

  final FlutterSecureStorage _storage;

  String? _accessToken;
  bool _accessLoaded = false;
  String? _cachedUserName;
  bool _userNameLoaded = false;

  Future<String?> readAccessToken() async {
    if (_accessLoaded) return _accessToken;
    _accessToken = await _storage.read(key: _accessTokenKey);
    _accessLoaded = true;
    return _accessToken;
  }

  Future<void> writeAccessToken(String token) {
    _accessToken = token;
    _accessLoaded = true;
    return _storage.write(key: _accessTokenKey, value: token);
  }

  Future<String?> readCachedUserName() async {
    if (_userNameLoaded) return _cachedUserName;
    _cachedUserName = await _storage.read(key: _cachedUserNameKey);
    _userNameLoaded = true;
    return _cachedUserName;
  }

  Future<void> writeCachedUserName(String name) {
    _cachedUserName = name.trim();
    _userNameLoaded = true;
    return _storage.write(key: _cachedUserNameKey, value: _cachedUserName);
  }

  Future<void> clearCachedUserName() {
    _cachedUserName = null;
    _userNameLoaded = true;
    return _storage.delete(key: _cachedUserNameKey);
  }

  Future<void> clear() async {
    _accessToken = null;
    _accessLoaded = true;
    _cachedUserName = null;
    _userNameLoaded = true;
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _cachedUserNameKey);
  }
}
