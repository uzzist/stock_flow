import '../user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity?> getCurrentUser();
  Future<void> verifySession();
  Future<UserEntity> login({
    required String username,
    required String password,
  });
  Future<void> logout();
}
