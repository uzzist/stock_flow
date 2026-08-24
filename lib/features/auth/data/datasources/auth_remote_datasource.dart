class UserModel {
  final String id;
  final String email;
  final String name;

  const UserModel({required this.id, required this.email, required this.name});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'email': email, 'name': name};
}

abstract class AuthRemoteDatasource {
  Future<UserModel> login(String email, String password);
}

class FakeAuthRemoteDatasourceImpl implements AuthRemoteDatasource {
  @override
  Future<UserModel> login(String email, String password) async {
    // Simulate API round-trip delay
    await Future.delayed(const Duration(seconds: 1));

    if (email == 'admin@stockflow.com' && password == 'password') {
      return const UserModel(
        id: 'usr_001',
        email: 'admin@stockflow.com',
        name: 'Muhammad Uzair',
      );
    }
    throw Exception('INVALID_CREDENTIALS');
  }
}
