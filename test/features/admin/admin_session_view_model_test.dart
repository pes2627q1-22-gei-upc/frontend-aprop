import 'dart:async';

import 'package:aprop/features/admin/models/admin_failure.dart';
import 'package:aprop/features/admin/models/admin_identity.dart';
import 'package:aprop/features/admin/models/admin_moderator.dart';
import 'package:aprop/features/admin/presentation/view_models/admin_session_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'admin_fakes.dart';

Future<void> flush() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeAdminAuthRepository auth;
  late FakeAdminAccessRepository access;
  late AdminSessionViewModel vm;
  setUp(() {
    auth = FakeAdminAuthRepository();
    access = FakeAdminAccessRepository();
    vm = AdminSessionViewModel(authRepository: auth, accessRepository: access);
  });
  tearDown(() async {
    vm.dispose();
    await auth.changes.close();
  });

  test('starts signed out without consulting protected endpoints', () async {
    vm.start();
    vm.start();
    await flush();
    expect(vm.state, AdminSessionState.signedOut);
    expect(vm.moderator, isNull);
    expect(access.calls, 0);
  });

  test('a restored Firebase account waits for backend authorization', () async {
    final pending = Completer<AdminModerator>();
    auth.identity = moderatorIdentity;
    access.response = () => pending.future;
    vm.start();
    await flush();
    expect(vm.state, AdminSessionState.checking);
    expect(vm.moderator, isNull);
    pending.complete(moderator);
    await flush();
    expect(vm.state, AdminSessionState.authorized);
    expect(vm.moderator, moderator);
  });

  for (final (failure, state) in [
    (AdminFailure.forbidden, AdminSessionState.forbidden),
    (AdminFailure.sessionExpired, AdminSessionState.expired),
    (AdminFailure.network, AdminSessionState.error),
    (AdminFailure.unavailable, AdminSessionState.error),
  ]) {
    test('$failure clears all privileged data and supports retry', () async {
      auth.identity = moderatorIdentity;
      vm.start();
      await flush();
      expect(vm.moderator, isNotNull);
      access.response = () async => throw failure;
      await vm.verifyAccess();
      expect(vm.state, state);
      expect(vm.moderator, isNull);
      access.response = null;
      await vm.verifyAccess();
      expect(vm.state, AdminSessionState.authorized);
    });
  }

  test(
    'late success for another account cannot authorize the new one',
    () async {
      final pending = Completer<AdminModerator>();
      auth.identity = moderatorIdentity;
      access.response = () => pending.future;
      vm.start();
      await flush();
      access.response = () async => throw AdminFailure.forbidden;
      auth.emit(const AdminIdentity(uid: 'other', email: 'other@example.test'));
      await flush();
      pending.complete(moderator);
      await flush();
      expect(vm.state, AdminSessionState.forbidden);
      expect(vm.moderator, isNull);
    },
  );

  test('sign-out invalidates an in-flight role check', () async {
    final pending = Completer<AdminModerator>();
    auth.identity = moderatorIdentity;
    access.response = () => pending.future;
    vm.start();
    await flush();
    await vm.signOut();
    pending.complete(moderator);
    await flush();
    expect(vm.state, AdminSessionState.signedOut);
    expect(vm.moderator, isNull);
  });

  test(
    'backgrounding hides content; token renewal and resume revalidate role',
    () async {
      auth.identity = moderatorIdentity;
      vm.start();
      await flush();
      vm.suspend();
      expect(vm.state, AdminSessionState.checking);
      expect(vm.moderator, isNull);
      await vm.resume();
      expect(vm.state, AdminSessionState.authorized);
      access.response = () async => throw AdminFailure.forbidden;
      auth.emit(moderatorIdentity);
      await flush();
      expect(vm.state, AdminSessionState.forbidden);
      expect(access.calls, 3);
    },
  );

  test(
    'credentials are validated and duplicate submissions are blocked',
    () async {
      vm.start();
      await flush();
      await vm.signIn(email: 'wrong', password: 'x');
      expect(vm.loginFailure, AdminFailure.invalidEmail);
      await vm.signIn(email: 'mod@example.test', password: '');
      expect(vm.loginFailure, AdminFailure.passwordRequired);
      expect(auth.loginCalls, 0);
      auth.loginPending = Completer<void>();
      final login = vm.signIn(
        email: ' mod@example.test ',
        password: 'test-password',
      );
      await vm.signIn(email: 'mod@example.test', password: 'other');
      await vm.signInWithGoogle();
      expect(auth.loginCalls, 1);
      expect(auth.googleCalls, 0);
      expect(vm.isBusy, isTrue);
      auth.loginPending!.complete();
      await login;
      await flush();
      expect(auth.submittedEmail, 'mod@example.test');
      expect(auth.submittedPassword, 'test-password');
      expect(vm.state, AdminSessionState.authorized);
    },
  );

  test(
    'successful login without a session event does not grant access',
    () async {
      auth.emitOnLogin = false;
      vm.start();
      await flush();
      await vm.signIn(email: 'mod@example.test', password: 'test');
      expect(vm.state, AdminSessionState.signedOut);
      expect(access.calls, 0);
    },
  );

  test('cancelled Google popup is not an authorization or an error', () async {
    auth.googleChosen = false;
    vm.start();
    await flush();
    await vm.signInWithGoogle();
    expect(vm.state, AdminSessionState.signedOut);
    expect(vm.loginFailure, isNull);
    expect(access.calls, 0);
  });

  test('login failure is safe and can be cleared on input', () async {
    auth.loginError = AdminFailure.popupBlocked;
    vm.start();
    await flush();
    await vm.signInWithGoogle();
    expect(vm.loginFailure, AdminFailure.popupBlocked);
    vm.clearLoginFailure();
    expect(vm.loginFailure, isNull);
  });

  test(
    'auth stream failure and failed logout never retain an authorized profile',
    () async {
      auth.identity = moderatorIdentity;
      vm.start();
      await flush();
      auth.logoutError = StateError('failed logout');
      await vm.signOut();
      expect(vm.state, AdminSessionState.error);
      expect(vm.moderator, isNull);
      auth.changes.addError(StateError('stream error'));
      await flush();
      expect(vm.state, AdminSessionState.error);
      expect(vm.moderator, isNull);
    },
  );

  test('disposing invalidates late authorization and auth callbacks', () async {
    final pending = Completer<AdminModerator>();
    auth.identity = moderatorIdentity;
    access.response = () => pending.future;
    vm.start();
    await flush();
    var notifications = 0;
    vm.addListener(() => notifications++);
    vm.dispose();
    // Replace the disposed instance so teardown owns a live VM.
    final disposed = vm;
    vm = AdminSessionViewModel(authRepository: auth, accessRepository: access);
    pending.complete(moderator);
    await flush();
    expect(notifications, 0);
    expect(disposed.moderator, isNull);
  });
  test(
    'token events cannot authorize a suspended browser, including late success',
    () async {
      final pending = Completer<AdminModerator>();
      auth.identity = moderatorIdentity;
      access.response = () => pending.future;
      vm.start();
      await flush();
      vm.suspend();
      auth.emit(moderatorIdentity);
      await flush();
      expect(access.calls, 1);
      pending.complete(moderator);
      await flush();
      expect(vm.state, AdminSessionState.checking);
      expect(vm.moderator, isNull);
      await vm.verifyAccess();
      expect(access.calls, 1);
      access.response = null;
      await vm.resume();
      expect(access.calls, 2);
      expect(vm.state, AdminSessionState.authorized);
    },
  );

  test('resume and token events during failed logout cannot authorize a late result', () async {
    final pending = Completer<AdminModerator>();
    auth.identity = moderatorIdentity;
    access.response = () => pending.future;
    vm.start();
    await flush();
    auth.logoutPending = Completer<void>();
    auth.logoutError = StateError('logout failed');
    final logout = vm.signOut();
    await vm.resume();
    auth.emit(moderatorIdentity);
    await flush();
    expect(access.calls, 1);
    expect(vm.moderator, isNull);
    auth.logoutPending!.complete();
    await logout;
    expect(vm.state, AdminSessionState.error);
    pending.complete(moderator);
    await flush();
    expect(vm.state, AdminSessionState.error);
    expect(vm.moderator, isNull);
  });
}
