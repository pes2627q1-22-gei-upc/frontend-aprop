import 'dart:async';

import 'package:aprop/features/admin/models/admin_event.dart';
import 'package:aprop/features/admin/models/admin_moderation_failure.dart';
import 'package:aprop/features/admin/presentation/view_models/admin_backlog_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'admin_event_fakes.dart';

void main() {
  late FakeAdminEventsRepository repository;
  late AdminBacklogViewModel vm;
  AdminEventPage page(List<AdminEvent> events, {int? next, int? total = 1}) =>
      AdminEventPage(
        events: events,
        nextPage: next,
        pendingCount: 7,
        total: total,
      );

  setUp(() {
    repository = FakeAdminEventsRepository();
    vm = AdminBacklogViewModel(repository: repository);
  });
  tearDown(() => vm.dispose());

  test('initial loading, empty and loaded states are distinct', () async {
    final pending = Completer<AdminEventPage>();
    repository.listResponse = (_, _) => pending.future;
    final load = vm.refresh();
    expect(vm.isLoading, isTrue);
    pending.complete(page([]));
    await load;
    expect(vm.events, isEmpty);
    expect(vm.isLoading, isFalse);
    expect(vm.hasMore, isFalse);
    repository.listResponse = null;
    await vm.refresh();
    expect(vm.events.single.id, 42);
    expect(vm.failure, isNull);
  });

  test(
    'failure and retry do not manufacture a successful empty result',
    () async {
      repository.listResponse = (_, _) async =>
          throw AdminModerationFailure.network;
      await vm.refresh();
      expect(vm.failure, AdminModerationFailure.network);
      repository.listResponse = null;
      await vm.refresh();
      expect(vm.failure, isNull);
      expect(vm.events, hasLength(1));
    },
  );

  test(
    'changing filters resets pages and ignores the earlier response',
    () async {
      final pending = Completer<AdminEventPage>();
      repository.listResponse = (filter, _) async =>
          filter.query == 'old' ? pending.future : page([eventFixture(id: 2)]);
      final old = vm.apply(const AdminEventFilter(query: 'old'));
      await vm.apply(
        const AdminEventFilter(
          status: AdminReviewStatus.approved,
          query: 'new',
        ),
      );
      pending.complete(page([eventFixture(id: 1)]));
      await old;
      expect(vm.events.single.id, 2);
      expect(vm.filter.query, 'new');
      expect(repository.pages, [0, 0]);
    },
  );

  test(
    'empty filtered pages keep scanning before declaring an empty backlog',
    () async {
      repository.listResponse = (_, n) async => n < 2
          ? page([], next: n + 1, total: null)
          : page([eventFixture()], total: null);
      await vm.apply(
        const AdminEventFilter(alerts: AdminAlertFilter.unflagged),
      );
      expect(repository.pages, [0, 1, 2]);
      expect(vm.events, hasLength(1));
      expect(vm.total, isNull);
    },
  );

  test(
    'scanning is bounded per interaction and continues without gaps',
    () async {
      repository.listResponse = (_, n) async =>
          page([], next: n + 1, total: null);
      await vm.refresh();
      expect(repository.pages, [0, 1, 2, 3, 4]);
      expect(vm.hasMore, isTrue);
      expect(vm.isLoading, isFalse);
      repository.listResponse = (_, n) async =>
          page([eventFixture(id: n)], total: null);
      await vm.loadMore();
      expect(repository.pages.last, 5);
      expect(vm.events.single.id, 5);
    },
  );

  test('load more is single-flight, keeps previous results and retries failed page', () async {
    repository.listResponse = (_, _) async =>
        page([eventFixture()], next: 1, total: 2);
    await vm.refresh();
    final pending = Completer<AdminEventPage>();
    repository.listResponse = (_, _) => pending.future;
    final load = vm.loadMore();
    await vm.loadMore();
    expect(repository.pages, [0, 1]);
    expect(vm.events, hasLength(1));
    pending.completeError(AdminModerationFailure.network);
    await load;
    expect(vm.events, hasLength(1));
    expect(vm.failure, AdminModerationFailure.network);
    repository.listResponse = (_, n) async =>
        page([eventFixture(id: 43)], total: 2);
    await vm.loadMore();
    expect(repository.pages, [0, 1, 1]);
    expect(vm.events.map((e) => e.id), [42, 43]);
  });

  test('duplicates caused by moving offsets are not rendered twice', () async {
    repository.listResponse = (_, n) async => n == 0
        ? page([eventFixture()], next: 1, total: 2)
        : page([eventFixture()], total: 2);
    await vm.refresh();
    await vm.loadMore();
    expect(vm.events, hasLength(1));
  });

  test('a filter change cancels further scanning of old empty pages', () async {
    final pending = Completer<AdminEventPage>();
    repository.listResponse = (f, n) => f.query == 'old'
        ? pending.future
        : Future.value(page([eventFixture()]));
    final old = vm.apply(const AdminEventFilter(query: 'old'));
    await vm.apply(const AdminEventFilter());
    pending.complete(page([], next: 1));
    await old;
    expect(repository.pages, [0, 0]);
    expect(vm.events, hasLength(1));
  });

  test('dispose suppresses late responses and notifications', () async {
    final pending = Completer<AdminEventPage>();
    repository.listResponse = (_, _) => pending.future;
    final local = AdminBacklogViewModel(repository: repository);
    var calls = 0;
    local.addListener(() => calls++);
    final load = local.refresh();
    local.dispose();
    pending.complete(page([eventFixture()]));
    await load;
    expect(calls, 1);
    expect(local.events, isEmpty);
  });
}
