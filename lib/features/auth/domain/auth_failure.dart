abstract class AuthFailure implements Exception {
  final String message;
  const AuthFailure(this.message);

  @override
  String toString() => message;
}

class InvalidCredentialsFailure extends AuthFailure {
  const InvalidCredentialsFailure()
    : super('Invalid username or password combination.');
}

class NetworkFailure extends AuthFailure {
  const NetworkFailure()
    : super('Unable to reach warehouse server. Please check connection.');
}

class SessionStorageFailure extends AuthFailure {
  const SessionStorageFailure()
    : super('Could not save your session on this device.');
}

class SessionExpiredFailure extends AuthFailure {
  const SessionExpiredFailure()
    : super('Your session has expired. Please sign in again.');
}
