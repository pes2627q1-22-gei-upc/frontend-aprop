import 'dart:async';

import 'package:aprop/features/admin/models/admin_report.dart';
import 'package:aprop/features/admin/models/admin_moderation_failure.dart';
import 'package:aprop/features/admin/presentation/view_models/admin_reports_view_model.dart';
import 'package:aprop/features/admin/presentation/view_models/admin_report_details_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'admin_report_fakes.dart';
import 'admin_fakes.dart';

void main() {
  late FakeAdminReportsRepository repo;
  setUp(() => repo = FakeAdminReportsRepository());
  test('List loading, pagination, deduplication and failed continuation preserve rows', () async {
    final pending = Completer<AdminReportPage>();
    repo.onPage = (_, page) => page == 0
        ? pending.future
        : Future.error(AdminModerationFailure.network);
    final vm = AdminReportsViewModel(repository: repo);
    addTearDown(vm.dispose);
    final task = vm.refresh();
    expect(vm.isLoading, isTrue);
    pending.complete(
      AdminReportPage(reports: [reportFixture()], total: 2, nextPage: 1),
    );
    await task;
    await vm.loadMore();
    expect(vm.reports.length, 1);
    expect(vm.failure, AdminModerationFailure.network);
    repo.onPage = (_, page) async => AdminReportPage(
      reports: [reportFixture(), reportFixture(id: 9)],
      total: 2,
      nextPage: null,
    );
    await vm.loadMore();
    expect(vm.reports.map((r) => r.id), [8, 9]);
    expect(vm.failure, isNull);
  });
  test('Filter changes discard old replies and restart page zero', () async {
    final old = Completer<AdminReportPage>();
    repo.onPage = (_, _) => repo.pages.length == 1
        ? old.future
        : Future.value(AdminReportPage(reports: [], total: 0, nextPage: null));
    final vm = AdminReportsViewModel(repository: repo);
    addTearDown(vm.dispose);
    final task = vm.refresh();
    await vm.apply(const AdminReportFilter(state: AdminReportState.accepted));
    old.complete(
      AdminReportPage(reports: [reportFixture()], total: 1, nextPage: null),
    );
    await task;
    expect(vm.reports, isEmpty);
    expect(vm.filter.state, AdminReportState.accepted);
    expect(repo.pages, [0, 0]);
  });
  test(
    'List errors remain errors instead of false empty data and retry succeeds',
    () async {
      repo.onPage = (_, _) async => throw AdminModerationFailure.network;
      final vm = AdminReportsViewModel(repository: repo);
      addTearDown(vm.dispose);
      await vm.refresh();
      expect(vm.failure, AdminModerationFailure.network);
      expect(vm.total, isNull);
      repo.onPage = null;
      await vm.refresh();
      expect(vm.reports.length, 1);
    },
  );
  test('Disposed and invalid sessions discard pending list data', () async {
    var current = true;
    final pending = Completer<AdminReportPage>();
    repo.onPage = (_, _) => pending.future;
    final vm = AdminReportsViewModel(
      repository: repo,
      isSessionCurrent: () => current,
    );
    final task = vm.refresh();
    current = false;
    vm.dispose();
    pending.complete(
      AdminReportPage(reports: [reportFixture()], total: 1, nextPage: null),
    );
    await task;
    expect(vm.reports, isEmpty);
  });
  test(
    'Detail confirms a single resolution and disallows repeat changes',
    () async {
      final vm = AdminReportDetailsViewModel(
        repository: repo,
        reportId: 8,
        moderatorId: moderator.id,
      );
      addTearDown(vm.dispose);
      await vm.load();
      expect(vm.canResolve, isTrue);
      expect(
        await vm.resolve(AdminReportDecision.accept, '  Reason  '),
        isTrue,
      );
      expect(vm.report!.state, AdminReportState.accepted);
      expect(repo.reasons, ['Reason']);
      expect(vm.changeVersion, 1);
      expect(await vm.resolve(AdminReportDecision.reject, 'Again'), isFalse);
      expect(repo.decisions.length, 1);
    },
  );
  test('Own and already resolved reports have no available action', () async {
    for (final report in [
      reportFixture(owner: moderator.id),
      reportFixture(state: 'Rejected'),
    ]) {
      repo.report = report;
      final vm = AdminReportDetailsViewModel(
        repository: repo,
        reportId: 8,
        moderatorId: moderator.id,
      );
      await vm.load();
      expect(vm.canResolve, isFalse);
      expect(await vm.resolve(AdminReportDecision.accept, 'Reason'), isFalse);
      vm.dispose();
    }
    expect(repo.decisions, isEmpty);
  });
  test(
    'Reason boundary uses runes, blank/excessive reasons never write',
    () async {
      final vm = AdminReportDetailsViewModel(
        repository: repo,
        reportId: 8,
        moderatorId: moderator.id,
      );
      addTearDown(vm.dispose);
      await vm.load();
      for (final reason in ['  ', '😀' * 1001]) {
        expect(await vm.resolve(AdminReportDecision.reject, reason), isFalse);
      }
      expect(repo.decisions, isEmpty);
      expect(await vm.resolve(AdminReportDecision.reject, '😀' * 1000), isTrue);
    },
  );
  test('Duplicate clicks cannot race a pending write', () async {
    final pending = Completer<AdminReportResult>();
    repo.onResolve = (_, _, _) => pending.future;
    final vm = AdminReportDetailsViewModel(
      repository: repo,
      reportId: 8,
      moderatorId: moderator.id,
    );
    addTearDown(vm.dispose);
    await vm.load();
    final task = vm.resolve(AdminReportDecision.accept, 'Reason');
    expect(vm.isSaving, isTrue);
    expect(await vm.resolve(AdminReportDecision.reject, 'Other'), isFalse);
    await vm.load();
    expect(repo.reads, 1);
    pending.complete(
      AdminReportResult(report: reportFixture(state: 'Accepted')),
    );
    expect(await task, isTrue);
    expect(repo.decisions.length, 1);
  });
  test(
    'Ambiguous write requires explicit read and never repeats POST',
    () async {
      repo.onResolve = (_, _, _) async => throw AdminModerationFailure.network;
      final vm = AdminReportDetailsViewModel(
        repository: repo,
        reportId: 8,
        moderatorId: moderator.id,
      );
      addTearDown(vm.dispose);
      await vm.load();
      expect(await vm.resolve(AdminReportDecision.accept, 'Reason'), isFalse);
      expect(vm.canResolve, isFalse);
      expect(vm.changeVersion, 0);
      expect(await vm.resolve(AdminReportDecision.accept, 'Reason'), isFalse);
      repo.report = reportFixture(state: 'Accepted');
      await vm.load();
      expect(vm.report!.state, AdminReportState.accepted);
      expect(vm.changeVersion, 1);
      expect(repo.decisions.length, 1);
    },
  );
  test('Conflict reloads a decision made by another moderator', () async {
    repo.onResolve = (_, _, _) async => throw AdminModerationFailure.conflict;
    final vm = AdminReportDetailsViewModel(
      repository: repo,
      reportId: 8,
      moderatorId: moderator.id,
    );
    addTearDown(vm.dispose);
    await vm.load();
    await vm.resolve(AdminReportDecision.reject, 'Reason');
    repo.report = reportFixture(state: 'Rejected');
    await vm.load();
    expect(vm.canResolve, isFalse);
    expect(vm.failure, isNull);
  });
  test(
    'A session change or dispose during a write cannot publish a result',
    () async {
      var current = true;
      final pending = Completer<AdminReportResult>();
      repo.onResolve = (_, _, _) => pending.future;
      final vm = AdminReportDetailsViewModel(
        repository: repo,
        reportId: 8,
        moderatorId: moderator.id,
        isSessionCurrent: () => current,
      );
      await vm.load();
      final task = vm.resolve(AdminReportDecision.accept, 'Reason');
      current = false;
      vm.dispose();
      pending.complete(
        AdminReportResult(report: reportFixture(state: 'Accepted')),
      );
      expect(await task, isFalse);
      expect(vm.changeVersion, 0);
    },
  );
  test('An uncertain POST invalidates its session owner even after the detail is disposed', () async {
    final pending = Completer<AdminReportResult>();
    repo.onResolve = (_, _, _) => pending.future;
    var invalidations = 0;
    final vm = AdminReportDetailsViewModel(
      repository: repo,
      reportId: 8,
      moderatorId: moderator.id,
      isSessionCurrent: () => true,
      onInvalidated: () => invalidations++,
    );
    await vm.load();
    final task = vm.resolve(AdminReportDecision.accept, 'Reason');
    vm.dispose();
    pending.completeError(AdminModerationFailure.network);
    expect(await task, isFalse);
    expect(vm.changeVersion, 0);
    expect(invalidations, 1);
  });
  test('An old authenticated session cannot invalidate a new session after a late POST', () async {
    var current = true;
    var invalidations = 0;
    final pending = Completer<AdminReportResult>();
    repo.onResolve = (_, _, _) => pending.future;
    final vm = AdminReportDetailsViewModel(
      repository: repo,
      reportId: 8,
      moderatorId: moderator.id,
      isSessionCurrent: () => current,
      onInvalidated: () => invalidations++,
    );
    await vm.load();
    final task = vm.resolve(AdminReportDecision.accept, 'Reason');
    current = false;
    vm.dispose();
    pending.complete(
      AdminReportResult(report: reportFixture(state: 'Accepted')),
    );
    expect(await task, isFalse);
    expect(invalidations, 0);
  });
  test('Role rejection does not trigger fresh privileged reads through invalidation', () async {
    var invalidations = 0;
    repo.onResolve = (_, _, _) async => throw AdminModerationFailure.forbidden;
    final vm = AdminReportDetailsViewModel(
      repository: repo,
      reportId: 8,
      moderatorId: moderator.id,
      onInvalidated: () => invalidations++,
    );
    addTearDown(vm.dispose);
    await vm.load();
    await vm.resolve(AdminReportDecision.reject, 'Reason');
    expect(invalidations, 0);
  });
}
