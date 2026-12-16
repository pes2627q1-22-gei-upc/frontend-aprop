import 'dart:async';

import 'package:aprop/features/admin/models/admin_event.dart';
import 'package:aprop/features/admin/models/admin_moderation_failure.dart';
import 'package:aprop/features/admin/presentation/view_models/admin_event_details_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'admin_event_fakes.dart';
import 'admin_fakes.dart';

void main() {
  late FakeAdminEventsRepository repository;
  late AdminEventDetailsViewModel vm;
  setUp(() {
    repository = FakeAdminEventsRepository();
    vm = AdminEventDetailsViewModel(
      repository: repository,
      eventId: 42,
      moderatorId: moderator.id,
    );
  });
  tearDown(() => vm.dispose());

  test('load error can be retried and does not enable actions', () async {
    repository.detailResponse = (_) async =>
        throw AdminModerationFailure.notFound;
    await vm.load();
    expect(vm.failure, AdminModerationFailure.notFound);
    expect(vm.canApprove, isFalse);
    repository.detailResponse = null;
    await vm.load();
    expect(vm.canApprove, isTrue);
    expect(vm.canWithdraw, isTrue);
  });

  test(
    'own events cannot be approved or withdrawn, including UUID letter case',
    () async {
      repository.current = eventFixture(creator: moderator.id.toUpperCase());
      await vm.load();
      expect(await vm.approve(), isFalse);
      expect(await vm.withdraw('Motiu'), isFalse);
      expect(repository.approveCalls, 0);
      expect(repository.withdrawCalls, 0);
    },
  );

  test(
    'approved event allows withdrawal only; withdrawn allows neither action',
    () async {
      repository.current = eventFixture(status: 'Approved');
      await vm.load();
      expect(vm.canApprove, isFalse);
      expect(vm.canWithdraw, isTrue);
      repository.current = eventFixture(
        status: 'Withdrawn',
        state: 'Withdrawn',
      );
      await vm.load();
      expect(vm.canApprove, isFalse);
      expect(vm.canWithdraw, isFalse);
    },
  );

  test(
    'approval disables concurrent actions and waits for server confirmation',
    () async {
      await vm.load();
      final pending = Completer<AdminEvent>();
      repository.approveResponse = (_) => pending.future;
      final save = vm.approve();
      expect(vm.isSaving, isTrue);
      expect(vm.detail!.event.reviewStatus, AdminReviewStatus.pending);
      expect(await vm.approve(), isFalse);
      expect(await vm.withdraw('Motiu'), isFalse);
      await vm.load();
      expect(repository.detailCalls, 1);
      repository.current = eventFixture(status: 'Approved');
      pending.complete(repository.current);
      expect(await save, isTrue);
      expect(vm.detail!.event.reviewStatus, AdminReviewStatus.approved);
      expect(vm.reportsCurrent, isTrue);
      expect(repository.approveCalls, 1);
    },
  );

  test(
    'withdrawal validates trimmed Unicode scalar length and refreshes detail',
    () async {
      await vm.load();
      for (final reason in [' ', 'x' * 1001]) {
        expect(await vm.withdraw(reason), isFalse);
      }
      expect(repository.withdrawCalls, 0);
      expect(await vm.withdraw('  ${'🎭' * 1000}  '), isTrue);
      expect(repository.submittedReason!.runes.length, 1000);
      expect(vm.detail!.event.isWithdrawn, isTrue);
    },
  );

  test(
    'failed mutation retains event, requires refresh and never reports success',
    () async {
      await vm.load();
      repository.withdrawResponse = (_, _) async =>
          throw AdminModerationFailure.network;
      expect(await vm.withdraw('Motiu'), isFalse);
      expect(vm.detail!.event.isWithdrawn, isFalse);
      expect(vm.canWithdraw, isFalse);
      expect(await vm.withdraw('Motiu'), isFalse);
      expect(repository.withdrawCalls, 1);
      repository.withdrawResponse = null;
      await vm.load();
      expect(vm.canWithdraw, isTrue);
    },
  );

  test('a failed follow-up GET preserves confirmed withdrawal and does not retry POST', () async {
    await vm.load();
    repository.detailResponse = (_) async =>
        throw AdminModerationFailure.network;
    expect(await vm.withdraw('Motiu'), isTrue);
    expect(vm.detail!.event.isWithdrawn, isTrue);
    expect(vm.reportsCurrent, isFalse);
    expect(vm.detail!.reports, isEmpty);
    expect(vm.failure, AdminModerationFailure.network);
    expect(repository.withdrawCalls, 1);
    expect(vm.canApprove, isFalse);
  });

  test(
    'dispose during action does not publish an update or fetch another detail',
    () async {
      final local = AdminEventDetailsViewModel(
        repository: repository,
        eventId: 42,
        moderatorId: moderator.id,
      );
      await local.load();
      final pending = Completer<AdminEvent>();
      repository.approveResponse = (_) => pending.future;
      var calls = 0;
      local.addListener(() => calls++);
      final save = local.approve();
      local.dispose();
      pending.complete(eventFixture(status: 'Approved'));
      expect(await save, isFalse);
      expect(calls, 1);
      expect(repository.detailCalls, 1);
    },
  );
}
