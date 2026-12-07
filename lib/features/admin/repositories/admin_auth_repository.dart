import '../models/admin_identity.dart';

/// Authentication only: no registration form, profile sync or role cache.
abstract interface class AdminAuthRepository {
  /// Emits the current identity immediately, and subsequent token/session changes.
  Stream<AdminIdentity?> identityChanges();

  Future<void> signIn({required String email, required String password});

  /// False means the user closed the provider window without choosing an account.
  Future<bool> signInWithGoogle();

  Future<void> signOut();
  Future<String?> currentIdToken();
}
