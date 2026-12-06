import 'package:firebase_auth/firebase_auth.dart';

import '../models/admin_failure.dart';
import '../models/admin_identity.dart';
import '../repositories/admin_auth_repository.dart';

/// Shares the Firebase project with AProp!, without running the mobile
/// onboarding/profile writes before the server has checked the moderator role.
class FirebaseAdminAuthRepository implements AdminAuthRepository {
  FirebaseAdminAuthRepository({required this._auth});

  final FirebaseAuth _auth;

  @override
  Stream<AdminIdentity?> identityChanges() => _auth.idTokenChanges().map(
    (user) => user == null
        ? null
        : AdminIdentity(uid: user.uid, email: user.email ?? ''),
  );

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (error) {
      throw _failure(error.code);
    }
  }

  @override
  Future<bool> signInWithGoogle() async {
    try {
      // Start the popup synchronously from the click; an earlier await can
      // lose browser user activation and make the popup get blocked.
      await _auth.signInWithPopup(GoogleAuthProvider());
      return true;
    } on FirebaseAuthException catch (error) {
      if (error.code == 'popup-closed-by-user' ||
          error.code == 'cancelled-popup-request') {
        return false;
      }
      throw _failure(error.code);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (error) {
      throw _failure(error.code);
    }
  }

  @override
  Future<String?> currentIdToken() async {
    try {
      return await _auth.currentUser?.getIdToken();
    } on FirebaseAuthException catch (error) {
      throw _failure(error.code);
    }
  }

  static AdminFailure _failure(String code) => switch (code) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' ||
    'invalid-email' ||
    'user-disabled' => AdminFailure.invalidCredentials,
    'network-request-failed' => AdminFailure.network,
    'too-many-requests' => AdminFailure.tooManyRequests,
    'popup-blocked' => AdminFailure.popupBlocked,
    'user-token-expired' || 'invalid-user-token' => AdminFailure.sessionExpired,
    _ => AdminFailure.unexpected,
  };
}
