abstract class AuthFailure implements Exception {
  final String message;
  const AuthFailure(this.message);

  @override
  String toString() => message;
}

class InvalidCredentialsFailure extends AuthFailure {
  const InvalidCredentialsFailure()
    : super('Invalid email or password combination.');
}

class NetworkFailure extends AuthFailure {
  const NetworkFailure()
    : super('Unable to reach warehouse server. Please check connection.');
}
