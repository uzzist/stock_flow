import 'package:stock_flow/core/storage/session_storage.dart';

class FakeSessionStorage implements SessionStorage {
  AuthTokens? tokens;
  String? user;

  @override
  Future<AuthTokens?> readTokens() async => tokens;
  @override
  Future<void> saveTokens(AuthTokens value) async => tokens = value;
  @override
  Future<String?> readUser() async => user;
  @override
  Future<void> saveUser(String userJson) async => user = userJson;
  @override
  Future<void> clear() async {
    tokens = null;
    user = null;
  }
}
