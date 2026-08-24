import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/user_entity.dart';

class AuthNotifier extends AsyncNotifier<UserEntity?> {
  @override
  Future<UserEntity?> build() async {
    // Simulated auth status check on startup (e.g., checking local secure storage token)
    return null; // Null means unauthenticated initially
  }

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      // Simulate network authentication request delay
      await Future.delayed(const Duration(seconds: 1));

      if (email == 'admin@stockflow.com' && password == 'password') {
        return const UserEntity(
          id: 'usr_001',
          email: 'admin@stockflow.com',
          name: 'Muhammad Uzair',
        );
      }
      throw Exception('Invalid warehouse credentials.');
    });
  }

  Future<void> logout() async {
    state = const AsyncLoading();
    await Future.delayed(const Duration(milliseconds: 500));
    state = const AsyncData(null);
  }
}

// Explicit Provider Declaration
final authNotifierProvider = AsyncNotifierProvider<AuthNotifier, UserEntity?>(
  AuthNotifier.new,
);
