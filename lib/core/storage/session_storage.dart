import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthTokens {
  final String access;
  final String refresh;

  const AuthTokens({required this.access, required this.refresh});
}

abstract class SessionStorage {
  Future<AuthTokens?> readTokens();
  Future<void> saveTokens(AuthTokens tokens);
  Future<String?> readUser();
  Future<void> saveUser(String userJson);
  Future<void> clear();
}

class SecureSessionStorage implements SessionStorage {
  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';
  static const _userKey = 'user';

  final FlutterSecureStorage _storage;

  const SecureSessionStorage(this._storage);

  @override
  Future<AuthTokens?> readTokens() async {
    final access = await _storage.read(key: _accessKey);
    final refresh = await _storage.read(key: _refreshKey);
    if (access == null || refresh == null) return null;
    return AuthTokens(access: access, refresh: refresh);
  }

  @override
  Future<void> saveTokens(AuthTokens tokens) async {
    await _storage.write(key: _accessKey, value: tokens.access);
    await _storage.write(key: _refreshKey, value: tokens.refresh);
  }

  @override
  Future<String?> readUser() => _storage.read(key: _userKey);

  @override
  Future<void> saveUser(String userJson) =>
      _storage.write(key: _userKey, value: userJson);

  @override
  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _userKey);
  }
}

final sessionStorageProvider = Provider<SessionStorage>(
  (ref) => const SecureSessionStorage(
    FlutterSecureStorage(
      // Avoids needing a provisioning profile to run on macOS.
      mOptions: MacOsOptions(usesDataProtectionKeychain: false),
    ),
  ),
);
