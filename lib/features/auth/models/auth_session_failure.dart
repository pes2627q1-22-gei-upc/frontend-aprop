import 'auth_failure.dart';

/// A session-scoped failure must never invalidate a later login.
class AuthSessionFailure implements Exception {
  const AuthSessionFailure(this.failure, this.scope);
  final AuthFailure failure;
  final Object scope;
}

/// Ignore an obsolete profile resolution rather than publishing its user.
class AuthSessionChanged implements Exception {
  const AuthSessionChanged();
}
