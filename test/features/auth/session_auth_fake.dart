import 'dart:async';

import 'package:aprop/features/auth/models/app_user.dart';
import 'package:aprop/features/auth/models/auth_failure.dart';
import 'package:aprop/features/auth/models/auth_session_failure.dart';
import 'package:aprop/features/auth/repositories/auth_session_access.dart';

import 'fake_auth_repository.dart';

const sessionUser = AppUser(
  id: 'firebase-a',
  serverId: 'aaaaaaaa-bbbb-4ccc-8ddd-eeeeeeeeeeee',
  email: 'account@example.test',
  firstName: 'Compte',
  lastName: 'Prova',
  emailVerified: true,
  username: 'prova',
);

class SessionAuthFake extends FakeAuthRepository implements AuthSessionAccess {
  SessionAuthFake({AppUser? user = sessionUser}) {
    signedInUser = user;
    scope = user == null ? null : Object();
  }
  final events = StreamController<AppUser?>.broadcast(sync: true);
  Object? scope;
  int signOutCalls = 0;
  Object? signOutError;
  Completer<void>? signOutPending;
  @override
  Object? get sessionScope => scope;
  void emit(AppUser? user) {
    signedInUser = user;
    scope = user == null ? null : Object();
    events.add(user);
  }

  @override
  void reportAccountDeactivated(Object? origin) {
    if (origin != null && identical(origin, scope)) {
      events.addError(
        AuthSessionFailure(AuthFailure.accountDeactivated, origin),
      );
    }
  }

  @override
  Stream<AppUser?> authStateChanges() => Stream.multi((controller) {
    controller.add(signedInUser);
    final sub = events.stream.listen(
      controller.add,
      onError: controller.addError,
    );
    controller.onCancel = sub.cancel;
  });
  @override
  Future<String?> currentIdToken() async =>
      scope == null ? null : 'session-token';
  @override
  Future<void> signOut() async {
    signOutCalls++;
    final owner = scope;
    await signOutPending?.future;
    if (signOutError case final error?) throw error;
    if (identical(owner, scope)) emit(null);
  }
}
