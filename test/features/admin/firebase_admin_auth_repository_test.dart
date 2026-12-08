import 'dart:async';

import 'package:aprop/features/admin/data/firebase_admin_auth_repository.dart';
import 'package:aprop/features/admin/models/admin_failure.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

class _Credential extends Fake implements UserCredential {}

class _User extends Fake implements User {
  @override
  String get uid => 'firebase-test-uid';
  @override
  String? get email => 'mod@example.test';
  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async =>
      'test-id-token';
}

class _Auth extends Fake implements FirebaseAuth {
  final identities = StreamController<User?>.broadcast();
  String? failure;
  String? email;
  String? password;
  AuthProvider? provider;
  int signOuts = 0;
  @override
  User? currentUser;

  @override
  Stream<User?> idTokenChanges() => identities.stream;
  void _fail() {
    if (failure case final code?) {
      throw FirebaseAuthException(code: code, message: 'private SDK error');
    }
  }

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    _fail();
    this.email = email;
    this.password = password;
    return _Credential();
  }

  @override
  Future<UserCredential> signInWithPopup(AuthProvider provider) async {
    this.provider = provider;
    _fail();
    return _Credential();
  }

  @override
  Future<void> signOut() async {
    _fail();
    signOuts++;
    currentUser = null;
  }
}

void main() {
  late _Auth auth;
  late FirebaseAdminAuthRepository repo;
  setUp(() {
    auth = _Auth();
    repo = FirebaseAdminAuthRepository(auth: auth);
  });
  tearDown(() => auth.identities.close());

  test(
    'maps Firebase token events without syncing or creating an API user',
    () async {
      final events = <String?>[];
      final sub = repo.identityChanges().listen(
        (identity) => events.add(identity?.uid),
      );
      auth.identities.add(_User());
      auth.identities.add(null);
      await Future<void>.delayed(Duration.zero);
      expect(events, ['firebase-test-uid', null]);
      await sub.cancel();
    },
  );

  test(
    'signs into the existing Firebase account and reads its ID token',
    () async {
      await repo.signIn(email: 'mod@example.test', password: 'test-password');
      expect(auth.email, 'mod@example.test');
      expect(auth.password, 'test-password');
      expect(await repo.currentIdToken(), isNull);
      auth.currentUser = _User();
      expect(await repo.currentIdToken(), 'test-id-token');
      await repo.signOut();
      expect(auth.signOuts, 1);
      expect(await repo.currentIdToken(), isNull);
    },
  );

  test(
    'opens the Google provider synchronously with the button action',
    () async {
      final login = repo.signInWithGoogle();
      expect(auth.provider, isA<GoogleAuthProvider>());
      expect(await login, isTrue);
    },
  );

  for (final code in ['popup-closed-by-user', 'cancelled-popup-request']) {
    test('$code is a silent cancellation', () async {
      auth.failure = code;
      expect(await repo.signInWithGoogle(), isFalse);
    });
  }

  for (final (code, failure) in [
    ('invalid-credential', AdminFailure.invalidCredentials),
    ('user-disabled', AdminFailure.invalidCredentials),
    ('network-request-failed', AdminFailure.network),
    ('too-many-requests', AdminFailure.tooManyRequests),
    ('popup-blocked', AdminFailure.popupBlocked),
    ('user-token-expired', AdminFailure.sessionExpired),
    ('unknown-error', AdminFailure.unexpected),
  ]) {
    test('Firebase $code exposes only a safe failure', () async {
      auth.failure = code;
      await expectLater(
        repo.signIn(email: 'mod@example.test', password: 'test'),
        throwsA(failure),
      );
    });
  }
}
