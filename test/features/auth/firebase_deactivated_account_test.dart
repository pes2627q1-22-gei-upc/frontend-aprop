import 'dart:async';

import 'package:aprop/features/auth/data/firebase_auth_repository.dart';
import 'package:aprop/features/auth/data/http_user_sync_repository.dart';
import 'package:aprop/features/auth/models/auth_failure.dart';
import 'package:aprop/features/auth/models/auth_session_failure.dart';
import 'package:aprop/features/auth/presentation/view_models/auth_session_view_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _User extends Fake implements User {
  _User(this.uid);
  @override
  final String uid;
  @override
  String? get email => 'account@example.test';
  @override
  String? get displayName => 'Compte Prova';
  @override
  bool get emailVerified => true;
  String? tokenFailure;
  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async {
    if (tokenFailure case final code?) throw FirebaseAuthException(code: code);
    return 'token-$uid';
  }
}

class _Auth extends Fake implements FirebaseAuth {
  _Auth(User? user) : currentUser = user;
  @override
  User? currentUser;
  final changes = StreamController<User?>.broadcast(sync: true);
  int signOuts = 0;
  String? loginFailure;
  Completer<void>? pendingSignOut;
  @override
  Stream<User?> userChanges() => Stream.multi((controller) {
    controller.add(currentUser);
    final sub = changes.stream.listen(
      controller.add,
      onError: controller.addError,
    );
    controller.onCancel = sub.cancel;
  });
  @override
  Future<void> signOut() async {
    signOuts++;
    await pendingSignOut?.future;
    currentUser = null;
    changes.add(null);
  }

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    throw FirebaseAuthException(code: loginFailure ?? 'user-disabled');
  }

  void emit(User? user) {
    currentUser = user;
    changes.add(user);
  }
}

class _Google extends Fake implements GoogleSignIn {
  Completer<void>? pendingInitialize;
  int signOuts = 0;
  @override
  Future<void> initialize({
    String? clientId,
    String? serverClientId,
    String? nonce,
    String? hostedDomain,
  }) async {
    await pendingInitialize?.future;
  }

  @override
  Future<void> signOut() async {
    signOuts++;
  }
}

class _Preferences extends Fake implements SharedPreferencesAsync {
  final values = <String, String>{};
  @override
  Future<String?> getString(String key) async => values[key];
  @override
  Future<void> setString(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    values.remove(key);
  }
}

Future<void> flush() => Future<void>.delayed(Duration.zero);
void main() {
  late _Auth auth;
  late _Preferences preferences;
  late FirebaseAuthRepository repo;
  late _Google google;
  String response = 'active';
  Completer<http.Response>? pending;
  setUp(() {
    auth = _Auth(_User('firebase-a'));
    preferences = _Preferences();
    google = _Google();
    final sync = HttpUserSyncRepository(
      baseUrl: Uri.parse('https://api.example.test'),
      idToken: () => auth.currentUser?.getIdToken() ?? Future.value(null),
      client: MockClient((_) async {
        if (pending != null) return pending!.future;
        if (response == 'deactivated') {
          return http.Response('{"error":"account deactivated"}', 403);
        }
        if (response == 'network') throw http.ClientException('offline');
        return http.Response(
          '{"user":{"id":"aaaaaaaa-bbbb-4ccc-8ddd-eeeeeeeeeeee","username":"prova","name":"Compte Prova","email":"account@example.test"}}',
          200,
        );
      }),
    );
    repo = FirebaseAuthRepository(
      userSync: sync,
      auth: auth,
      googleSignIn: google,
      preferences: preferences,
    );
  });
  tearDown(() async {
    await auth.changes.close();
    response = 'active';
    pending = null;
  });
  test('backend deactivation is never replaced by cached profile', () async {
    response = 'deactivated';
    preferences.values['auth.cachedUsername.firebase-a'] = 'cached';
    final errors = <Object>[];
    final users = <String?>[];
    final sub = repo.authStateChanges().listen(
      (u) => users.add(u?.username),
      onError: (Object e) => errors.add(e),
    );
    await flush();
    expect(users, isEmpty);
    expect(errors, isNotEmpty);
    expect(errors, everyElement(isA<AuthSessionFailure>()));
    expect(
      (errors.first as AuthSessionFailure).failure,
      AuthFailure.accountDeactivated,
    );
    await sub.cancel();
  });
  test('ordinary offline startup still uses the account cache', () async {
    response = 'network';
    preferences.values['auth.cachedUsername.firebase-a'] = 'cached';
    final user = await repo.authStateChanges().first;
    expect(user!.username, 'cached');
    expect(auth.signOuts, 0);
  });
  test('Firebase token user-disabled emits scoped error and closes real repository session', () async {
    final vm = AuthSessionViewModel(repository: repo);
    vm.start();
    await flush();
    expect(vm.user, isNotNull);
    (auth.currentUser! as _User).tokenFailure = 'user-disabled';
    await expectLater(
      repo.currentIdToken(),
      throwsA(AuthFailure.accountDeactivated),
    );
    await flush();
    expect(vm.isDeactivated, true);
    expect(vm.user, isNull);
    expect(auth.signOuts, 1);
    expect(auth.currentUser, isNull);
    vm.dispose();
  });
  test(
    'wrong password and network stay distinct from disabled login',
    () async {
      for (final pair in [
        ('user-disabled', AuthFailure.accountDeactivated),
        ('wrong-password', AuthFailure.invalidCredentials),
        ('network-request-failed', AuthFailure.network),
      ]) {
        auth.loginFailure = pair.$1;
        await expectLater(
          repo.signIn(
            usernameOrEmail: 'account@example.test',
            password: 'password',
          ),
          throwsA(pair.$2),
        );
      }
    },
  );
  test('stale backend deactivation cannot sign out a new identity', () async {
    final vm = AuthSessionViewModel(repository: repo);
    vm.start();
    await flush();
    final old = repo.sessionScope;
    auth.emit(_User('firebase-b'));
    await flush();
    repo.reportAccountDeactivated(old);
    await flush();
    expect(vm.user!.id, 'firebase-b');
    expect(vm.isDeactivated, false);
    expect(auth.signOuts, 0);
    vm.dispose();
  });
  test('an old profile rejection after account switch cannot deactivate new identity', () async {
    pending = Completer<http.Response>();
    final vm = AuthSessionViewModel(repository: repo);
    vm.start();
    await flush();
    auth.emit(_User('firebase-b'));
    final old = pending!;
    pending = null;
    old.complete(http.Response('{"error":"account deactivated"}', 403));
    await flush();
    await flush();
    expect(vm.isDeactivated, false);
    expect(vm.user!.id, 'firebase-b');
    expect(auth.signOuts, 0);
    vm.dispose();
  });
  test(
    'new login of same account gets a new scope and rejects stale failure',
    () async {
      final vm = AuthSessionViewModel(repository: repo);
      vm.start();
      await flush();
      final old = repo.sessionScope;
      auth.emit(null);
      auth.emit(_User('firebase-a'));
      await flush();
      expect(identical(old, repo.sessionScope), false);
      repo.reportAccountDeactivated(old);
      await flush();
      expect(vm.isDeactivated, false);
      expect(vm.user!.id, 'firebase-a');
      vm.dispose();
    },
  );
  test(
    'SDK user-disabled error stream reaches gate without cached fallback',
    () async {
      final vm = AuthSessionViewModel(repository: repo);
      vm.start();
      await flush();
      auth.changes.addError(FirebaseAuthException(code: 'user-disabled'));
      await flush();
      expect(vm.isDeactivated, true);
      expect(vm.user, isNull);
      expect(auth.currentUser, isNull);
      vm.dispose();
    },
  );
  for (final operation in ['delete', 'choose-username']) {
    test('$operation rejection invalidates the resolved session', () async {
      final vm = AuthSessionViewModel(repository: repo);
      vm.start();
      await flush();
      response = 'deactivated';
      await expectLater(
        operation == 'delete'
            ? repo.deleteAccount()
            : repo.chooseUsername('other'),
        throwsA(AuthFailure.accountDeactivated),
      );
      await flush();
      expect(vm.isDeactivated, true);
      expect(vm.user, isNull);
      expect(auth.currentUser, isNull);
      vm.dispose();
    });
  }
  test(
    'profile completing after sign-out cannot bypass a fresh backend check',
    () async {
      pending = Completer<http.Response>();
      final old = pending!;
      final vm = AuthSessionViewModel(repository: repo);
      vm.start();
      await flush();
      await repo.signOut();
      pending = null;
      response = 'deactivated';
      auth.emit(_User('firebase-a'));
      old.complete(
        http.Response(
          '{"user":{"id":"a","username":"old","name":"Old","email":"account@example.test"}}',
          200,
        ),
      );
      await flush();
      await flush();
      expect(vm.isDeactivated, true);
      expect(vm.user, isNull);
      expect(auth.signOuts, 2);
      vm.dispose();
    },
  );
  test(
    'new account remains available while previous Google cleanup is pending',
    () async {
      final vm = AuthSessionViewModel(repository: repo);
      vm.start();
      await flush();
      final cleanup = Completer<void>();
      google.pendingInitialize = cleanup;
      repo.reportAccountDeactivated(repo.sessionScope);
      await flush();
      expect(auth.currentUser, isNull);
      expect(vm.isSigningOut, false);
      expect(vm.canReturnToLogin, true);
      auth.emit(_User('firebase-b'));
      await flush();
      expect(vm.user!.id, 'firebase-b');
      expect(vm.isDeactivated, false);
      cleanup.complete();
      await flush();
      expect(auth.currentUser!.uid, 'firebase-b');
      expect(google.signOuts, 0);
      vm.dispose();
    },
  );
  test(
    'disabled token during first profile sync never falls back to cache',
    () async {
      (auth.currentUser! as _User).tokenFailure = 'user-disabled';
      preferences.values['auth.cachedUsername.firebase-a'] = 'cached';
      final vm = AuthSessionViewModel(repository: repo);
      vm.start();
      await flush();
      expect(vm.isDeactivated, true);
      expect(vm.user, isNull);
      expect(auth.currentUser, isNull);
      vm.dispose();
    },
  );
}
