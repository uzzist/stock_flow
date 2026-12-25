import '../../domain/auth_failure.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/user_entity.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource _remoteDatasource;

  AuthRepositoryImpl(this._remoteDatasource);

  @override
  Future<UserEntity?> getCurrentUser() async {
    return null;
  }

  @override
  Future<UserEntity> login({
    required String email,
    required String password,
  }) async {
    try {
      final userModel = await _remoteDatasource.login(email, password);

      // Map Data Model -> Domain Entity
      return UserEntity(
        id: userModel.id.toString(),
        email: userModel.email,
        name: '${userModel.firstName} ${userModel.lastName}'.trim(),
      );
    } catch (e) {
      if (e.toString().contains('Invalid credentials') ||
          e.toString().contains('400')) {
        throw const InvalidCredentialsFailure();
      }
      throw const NetworkFailure();
    }
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 300));
  }
}
