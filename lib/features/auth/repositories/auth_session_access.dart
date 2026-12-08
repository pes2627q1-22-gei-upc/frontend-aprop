/// Optional access invalidation for real authentication adapters. The opaque
/// scope changes across sign-out/account changes, including the same account.
abstract interface class AuthSessionAccess {
  Object? get sessionScope;
  void reportAccountDeactivated(Object? scope);
}
