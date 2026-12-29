import 'dart:convert';

import '../../../../core/network/api_exception.dart';
import '../../../../core/storage/session_storage.dart';
import '../../domain/auth_failure.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/user_entity.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource _remoteDatasource;
  final SessionStorage _storage;

  AuthRepositoryImpl(this._remoteDatasource, this._storage);

  @override
  Future<UserEntity?> getCurrentUser() async {
    try {
      if (await _storage.readTokens() == null) return null;
      final cached = await _storage.readUser();
      if (cached != null) return _decode(cached);
      return await _fetchAndCacheUser();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> verifySession() async {
    try {
      await _fetchAndCacheUser();
    } catch (_) {
      // Offline is fine; an expired session is reported by the interceptor.
    }
  }

  @override
  Future<UserEntity> login({
    required String username,
    required String password,
  }) async {
    try {
      final model = await _remoteDatasource.login(username, password);
      final user = _toEntity(model);
      await _storage.saveTokens(
        AuthTokens(access: model.token, refresh: model.refreshToken),
      );
      await _storage.saveUser(_encode(user));
      return user;
    } on ApiException catch (e) {
      throw switch (e.statusCode) {
        400 || 401 => const InvalidCredentialsFailure(),
        _ => const NetworkFailure(),
      };
    } catch (_) {
      throw const SessionStorageFailure();
    }
  }

  @override
  Future<void> logout() => _storage.clear();

  Future<UserEntity> _fetchAndCacheUser() async {
    final user = _toEntity(await _remoteDatasource.getCurrentUser());
    if (await _storage.readTokens() != null) {
      await _storage.saveUser(_encode(user));
    }
    return user;
  }

  UserEntity _toEntity(UserModel model) => UserEntity(
    id: model.id.toString(),
    email: model.email,
    name: '${model.firstName} ${model.lastName}'.trim(),
  );

  String _encode(UserEntity user) =>
      jsonEncode({'id': user.id, 'email': user.email, 'name': user.name});

  UserEntity _decode(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    return UserEntity(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
    );
  }
}
