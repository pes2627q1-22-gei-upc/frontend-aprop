import 'dart:async';

import 'package:aprop/features/auth/models/app_user.dart';
import 'package:aprop/features/auth/models/auth_failure.dart';
import 'package:aprop/features/auth/models/auth_session_failure.dart';
import 'package:aprop/features/auth/presentation/view_models/auth_session_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'session_auth_fake.dart';

Future<void> flush() => Future<void>.delayed(Duration.zero);
void main() {
  late SessionAuthFake repo;
  late AuthSessionViewModel vm;
  setUp(() {
    repo = SessionAuthFake();
    vm = AuthSessionViewModel(repository: repo);
  });
  tearDown(() async {
    vm.dispose();
    await repo.events.close();
  });
  test('resolves authenticated user and ordinary sign-out', () async {
    expect(vm.isLoading, true);
    vm.start();
    await flush();
    expect(vm.user, sessionUser);
    repo.emit(null);
    await flush();
    expect(vm.user, isNull);
    expect(vm.isDeactivated, false);
  });
  test(
    'deactivation blocks immediately, signs out once and retains explanation',
    () async {
      final pending = Completer<void>();
      repo.signOutPending = pending;
      vm.start();
      await flush();
      final scope = repo.scope;
      repo.reportAccountDeactivated(scope);
      await flush();
      expect(vm.user, isNull);
      expect(vm.isDeactivated, true);
      expect(vm.isSigningOut, true);
      expect(vm.canReturnToLogin, false);
      repo.reportAccountDeactivated(scope);
      await flush();
      expect(repo.signOutCalls, 1);
      pending.complete();
      await flush();
      expect(vm.isDeactivated, true);
      expect(vm.canReturnToLogin, true);
      vm.returnToLogin();
      expect(vm.isDeactivated, false);
      expect(vm.user, isNull);
    },
  );
  test(
    'failed sign-out keeps access blocked and offers explicit retry',
    () async {
      vm.start();
      await flush();
      repo.signOutError = StateError('provider');
      repo.reportAccountDeactivated(repo.scope);
      await flush();
      expect(vm.signOutFailed, true);
      vm.returnToLogin();
      expect(vm.isDeactivated, true);
      expect(vm.user, isNull);
      repo.signOutError = null;
      await vm.closeDeactivatedSession();
      expect(repo.signOutCalls, 2);
      expect(vm.canReturnToLogin, true);
    },
  );
  test(
    'late failure for a previous account or login cannot close current session',
    () async {
      vm.start();
      await flush();
      final old = repo.scope;
      repo.emit(
        const AppUser(
          id: 'firebase-b',
          email: 'other@example.test',
          firstName: 'Other',
          lastName: 'Account',
          emailVerified: true,
          username: 'other',
        ),
      );
      await flush();
      repo.events.addError(
        AuthSessionFailure(AuthFailure.accountDeactivated, old!),
      );
      await flush();
      expect(vm.user!.id, 'firebase-b');
      expect(repo.signOutCalls, 0);
      final oldB = repo.scope;
      repo.emit(null);
      repo.emit(repo.signedInUser ?? sessionUser);
      await flush();
      repo.events.addError(
        AuthSessionFailure(AuthFailure.accountDeactivated, oldB!),
      );
      await flush();
      expect(vm.isDeactivated, false);
      expect(repo.signOutCalls, 0);
    },
  );
  test(
    'a new session supersedes a pending cleanup without being signed out',
    () async {
      final pending = Completer<void>();
      repo.signOutPending = pending;
      vm.start();
      await flush();
      repo.reportAccountDeactivated(repo.scope);
      await flush();
      repo.emit(sessionUser);
      await flush();
      expect(vm.isDeactivated, false);
      pending.complete();
      await flush();
      expect(vm.user, sessionUser);
      expect(repo.scope, isNotNull);
    },
  );
  test(
    'network, generic errors and stale resolutions never imply deactivation',
    () async {
      vm.start();
      await flush();
      for (final error in [
        AuthFailure.network,
        StateError('unavailable'),
        const AuthSessionChanged(),
      ]) {
        repo.events.addError(error);
        await flush();
      }
      expect(vm.user, sessionUser);
      expect(vm.isDeactivated, false);
      expect(repo.signOutCalls, 0);
    },
  );
  test(
    'startup deactivation is explained even before a profile resolves',
    () async {
      vm.start();
      repo.events.addError(
        AuthSessionFailure(AuthFailure.accountDeactivated, repo.scope!),
      );
      await flush();
      expect(vm.user, isNull);
      expect(vm.isDeactivated, true);
    },
  );
  test('dispose cancels subscription and ignores cleanup completion', () async {
    final pending = Completer<void>();
    repo.signOutPending = pending;
    final local = AuthSessionViewModel(repository: repo);
    local.start();
    await flush();
    repo.reportAccountDeactivated(repo.scope);
    await flush();
    local.dispose();
    pending.complete();
    await flush();
    expect(local.user, isNull);
  });
}
