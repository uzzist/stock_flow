import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../../core/storage/session_storage.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/auth_failure.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/user_entity.dart';

// Datasource Provider (Injects DioClient)
final authRemoteDatasourceProvider = Provider<AuthRemoteDatasource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return AuthRemoteDatasourceImpl(dioClient);
});

// Repository Provider (Injects Datasource)
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remoteDatasource = ref.watch(authRemoteDatasourceProvider);
  return AuthRepositoryImpl(
    remoteDatasource,
    ref.watch(sessionStorageProvider),
  );
});

// AsyncNotifier (Injects Repository)
class AuthNotifier extends AsyncNotifier<UserEntity?> {
  AuthRepository get _repository => ref.read(authRepositoryProvider);

  @override
  Future<UserEntity?> build() async {
    final repository = ref.watch(authRepositoryProvider);
    final subscription = ref
        .watch(sessionExpiredProvider)
        .stream
        .listen((_) => _expireSession());
    ref.onDispose(subscription.cancel);

    final user = await repository.getCurrentUser();
    if (user != null) unawaited(repository.verifySession());
    return user;
  }

  void _expireSession() {
    // Clears the user first, because an error state keeps the previous value.
    state = const AsyncData(null);
    state = const AsyncError(SessionExpiredFailure(), StackTrace.empty);
  }

  Future<void> login(String username, String password) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      return _repository.login(username: username, password: password);
    });
  }

  Future<void> logout() async {
    state = const AsyncLoading();
    await _repository.logout();
    state = const AsyncData(null);
  }
}

final authNotifierProvider = AsyncNotifierProvider<AuthNotifier, UserEntity?>(
  AuthNotifier.new,
);
