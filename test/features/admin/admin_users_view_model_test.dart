import 'dart:async';

import 'package:aprop/features/admin/models/admin_user.dart';
import 'package:aprop/features/admin/models/admin_moderation_failure.dart';
import 'package:aprop/features/admin/presentation/view_models/admin_users_view_model.dart';
import 'package:aprop/features/admin/presentation/view_models/admin_user_details_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'admin_event_fakes.dart';
import 'admin_fakes.dart';
import 'admin_user_fakes.dart';

void main() {
  late FakeAdminUsersRepository repo;
  setUp(() => repo = FakeAdminUsersRepository());
  AdminUserDetailsViewModel detail({bool Function()? current}) {
    final vm = AdminUserDetailsViewModel(
      repository: repo,
      userId: creatorId,
      moderatorId: moderator.id,
      isSessionCurrent: current,
    );
    addTearDown(vm.dispose);
    return vm;
  }

  test(
    'list loads paginated data once, deduplicates overlap and preserves filter',
    () async {
      final pending = Completer<AdminUserPage>();
      repo.listResponse = (_, page) => page == 0
          ? Future.value(
              AdminUserPage(users: [userFixture()], total: 2, nextPage: 1),
            )
          : pending.future;
      final vm = AdminUsersViewModel(repository: repo);
      addTearDown(vm.dispose);
      await vm.apply(const AdminUserFilter(query: 'laia', onlyReported: true));
      final loading = vm.loadMore();
      await vm.loadMore();
      expect(vm.isLoadingMore, true);
      expect(repo.pages, [0, 1]);
      pending.complete(
        AdminUserPage(
          users: [
            userFixture(),
            userFixture(id: moderator.id),
          ],
          total: 2,
          nextPage: null,
        ),
      );
      await loading;
      expect(vm.users, hasLength(2));
      expect(vm.hasMore, false);
      expect(vm.filter.onlyReported, true);
    },
  );
  test('new filter ignores old query result and its error', () async {
    final pending = Completer<AdminUserPage>();
    repo.listResponse = (filter, _) => filter.query == 'old'
        ? pending.future
        : Future.value(AdminUserPage(users: [], total: 0, nextPage: null));
    final vm = AdminUsersViewModel(repository: repo);
    addTearDown(vm.dispose);
    final old = vm.apply(const AdminUserFilter(query: 'old'));
    await vm.apply(const AdminUserFilter(query: 'new'));
    pending.completeError(AdminModerationFailure.network);
    await old;
    expect(vm.users, isEmpty);
    expect(vm.failure, isNull);
    expect(vm.filter.query, 'new');
    expect(vm.isLoading, false);
  });
  test('load more failure retains rows and retries same page', () async {
    var failed = true;
    repo.listResponse = (_, page) async {
      if (page == 0) {
        return AdminUserPage(users: [userFixture()], total: 2, nextPage: 1);
      }
      if (failed) throw AdminModerationFailure.network;
      return AdminUserPage(
        users: [userFixture(id: moderator.id)],
        total: 2,
        nextPage: null,
      );
    };
    final vm = AdminUsersViewModel(repository: repo);
    addTearDown(vm.dispose);
    await vm.refresh();
    await vm.loadMore();
    expect(vm.users, hasLength(1));
    expect(vm.failure, AdminModerationFailure.network);
    failed = false;
    await vm.loadMore();
    expect(repo.pages, [0, 1, 1]);
    expect(vm.users, hasLength(2));
    expect(vm.failure, isNull);
  });
  test('list dispose and session loss ignore late responses', () async {
    for (final dispose in [false, true]) {
      var current = true;
      final pending = Completer<AdminUserPage>();
      repo.listResponse = (_, _) => pending.future;
      final vm = AdminUsersViewModel(
        repository: repo,
        isSessionCurrent: () => current,
      );
      var notifications = 0;
      vm.addListener(() => notifications++);
      final load = vm.refresh();
      final before = notifications;
      if (dispose) {
        vm.dispose();
      } else {
        current = false;
      }
      pending.complete(
        AdminUserPage(users: [userFixture()], total: 1, nextPage: null),
      );
      await load;
      expect(notifications, before);
      expect(vm.users, isEmpty);
      if (!dispose) vm.dispose();
    }
  });
  test('detail loading and typed error can be retried', () async {
    final pending = Completer<AdminUserDetail>();
    repo.detailResponse = (_) => pending.future;
    final vm = detail();
    final loading = vm.load();
    await vm.load();
    expect(repo.detailCalls, 1);
    expect(vm.isLoading, true);
    pending.completeError(AdminModerationFailure.notFound);
    await loading;
    expect(vm.failure, AdminModerationFailure.notFound);
    repo.detailResponse = null;
    await vm.load();
    expect(vm.detail, isNotNull);
    expect(vm.failure, isNull);
    expect(vm.canDeactivate, true);
  });
  test(
    'R14 and other moderator protection are enforced before repository',
    () async {
      for (final user in [
        userFixture(id: moderator.id),
        userFixture(isAdmin: true),
      ]) {
        repo.current = user;
        final vm = detail();
        await vm.load();
        expect(vm.canDeactivate, false);
        expect(await vm.deactivate('Motiu'), false);
        expect(repo.deactivateCalls, 0);
      }
      repo.current = userFixture(id: moderator.id, state: 'Deactivated');
      final vm = detail();
      await vm.load();
      expect(vm.canReactivate, false);
      expect(await vm.reactivate(), false);
      expect(repo.reactivateCalls, 0);
    },
  );
  test('empty and overlong reasons do not call backend', () async {
    final vm = detail();
    await vm.load();
    expect(await vm.deactivate('  '), false);
    expect(await vm.deactivate('a' * 1001), false);
    expect(repo.deactivateCalls, 0);
    expect(vm.failure, AdminModerationFailure.invalidInput);
  });
  test('write stays nonoptimistic, blocks duplicate clicks and refreshes related records', () async {
    final pending = Completer<AdminUserActionResult>();
    repo.actionResponse = () => pending.future;
    final vm = detail();
    await vm.load();
    final save = vm.deactivate(' Motiu ');
    expect(vm.isSaving, true);
    expect(vm.detail!.user.state, AdminAccountState.active);
    expect(await vm.deactivate('Again'), false);
    expect(await vm.reactivate(), false);
    expect(repo.deactivateCalls, 1);
    repo.current = userFixture(state: 'Deactivated');
    pending.complete(
      AdminUserActionResult(
        user: repo.current,
        affectedEvents: 2,
        firebaseSynced: false,
      ),
    );
    expect(await save, true);
    expect(repo.submittedReason, 'Motiu');
    expect(vm.detail!.user.state, AdminAccountState.deactivated);
    expect(vm.result!.firebaseSynced, false);
    expect(vm.relatedCurrent, true);
    expect(vm.canReactivate, true);
  });
  test('confirmed write plus failed refresh preserves state and blocks repeating mutation', () async {
    final vm = detail();
    await vm.load();
    repo.detailResponse = (_) async => throw AdminModerationFailure.network;
    expect(await vm.deactivate('Motiu'), true);
    expect(vm.detail!.user.state, AdminAccountState.deactivated);
    expect(vm.relatedCurrent, false);
    expect(vm.detail!.events, isEmpty);
    expect(vm.canReactivate, false);
    expect(repo.deactivateCalls, 1);
    repo.detailResponse = null;
    await vm.load();
    expect(vm.relatedCurrent, true);
    expect(vm.canReactivate, true);
  });
  test('ambiguous failed POST requires read before any retry', () async {
    final vm = detail();
    await vm.load();
    repo.actionResponse = () async => throw AdminModerationFailure.network;
    expect(await vm.deactivate('Motiu'), false);
    expect(vm.detail!.user.state, AdminAccountState.active);
    expect(vm.canDeactivate, false);
    expect(await vm.deactivate('Again'), false);
    expect(repo.deactivateCalls, 1);
    expect(vm.changeVersion, 0);
    repo.current = userFixture(state: 'Deactivated');
    await vm.load();
    expect(vm.changeVersion, 1);
    await vm.load();
    expect(vm.changeVersion, 1);
    expect(vm.canDeactivate, false);
    expect(vm.canReactivate, true);
  });
  test(
    'reactivation confirms active state and server restored count',
    () async {
      repo.current = userFixture(state: 'Deactivated');
      final vm = detail();
      await vm.load();
      expect(await vm.reactivate(), true);
      expect(vm.detail!.user.state, AdminAccountState.active);
      expect(vm.result!.affectedEvents, 1);
      expect(repo.reactivateCalls, 1);
    },
  );
  test(
    'session loss during mutation discards result and skips followup read',
    () async {
      var current = true;
      final pending = Completer<AdminUserActionResult>();
      repo.actionResponse = () => pending.future;
      final vm = detail(current: () => current);
      await vm.load();
      final save = vm.deactivate('Motiu');
      current = false;
      pending.complete(
        AdminUserActionResult(
          user: userFixture(state: 'Deactivated'),
          affectedEvents: 1,
          firebaseSynced: true,
        ),
      );
      expect(await save, false);
      expect(repo.detailCalls, 1);
      expect(vm.result, isNull);
      expect(vm.canDeactivate, false);
    },
  );
  test('disposed detail ignores in-flight load and does not notify', () async {
    final pending = Completer<AdminUserDetail>();
    repo.detailResponse = (_) => pending.future;
    final vm = AdminUserDetailsViewModel(
      repository: repo,
      userId: creatorId,
      moderatorId: moderator.id,
    );
    var notifications = 0;
    vm.addListener(() => notifications++);
    final load = vm.load();
    vm.dispose();
    pending.complete(userDetailFixture());
    await load;
    expect(notifications, 1);
    expect(vm.detail, isNull);
  });
}
