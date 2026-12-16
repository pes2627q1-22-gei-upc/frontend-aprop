import 'dart:async';

import 'package:aprop/features/reports/presentation/view_models/report_view_model.dart';
import 'package:aprop/features/reports/repositories/report_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'report_test_data.dart';

void main() {
  late FakeReportRepository repository;
  late ReportViewModel model;
  setUp(() {
    repository = FakeReportRepository();
    model = ReportViewModel(
      target: userTarget(),
      accountId: 'a',
      repository: repository,
    );
  });
  tearDown(() => model.dispose());
  test(
    'Whitespace and excessive length cannot submit; emoji limit matches server',
    () async {
      for (final value in ['  ', 'x' * 1001]) {
        model.setReason(value);
        expect(model.canSubmit, isFalse);
        expect(await model.submit(), isFalse);
      }
      expect(repository.submissions, isEmpty);
      model.setReason('😀' * 1000);
      expect(model.canSubmit, isTrue);
      expect(model.reasonError, isNull);
    },
  );
  test('One confirmed write trims reason and clears private draft', () async {
    model.setReason('  Motiu  ');
    expect(await model.submit(), isTrue);
    expect(repository.submissions.single.reason, 'Motiu');
    expect(repository.submissions.single.accountId, 'a');
    expect(model.submitted, isTrue);
    expect(model.reason, isEmpty);
    expect(await model.submit(), isFalse);
    model.setReason('Again');
    expect(model.reason, isEmpty);
  });
  test('Concurrent taps and edits during write cannot duplicate or change the submitted draft', () async {
    repository.pending = Completer<void>();
    model.setReason('Motiu');
    final task = model.submit();
    expect(model.isSubmitting, isTrue);
    model.setReason('Other');
    expect(await model.submit(), isFalse);
    expect(repository.submissions.length, 1);
    repository.pending!.complete();
    expect(await task, isTrue);
  });
  for (final failure in ReportFailureKind.values) {
    test(
      '${failure.name} preserves draft with localized feedback and no automatic retry',
      () async {
        repository.error = ReportFailure(failure);
        model.setReason('Motiu');
        expect(await model.submit(), isFalse);
        expect(model.errorMessage, isNotEmpty);
        expect(model.reason, 'Motiu');
        expect(repository.submissions.length, 1);
        expect(model.canSubmit, failure != ReportFailureKind.alreadyPending);
        if (failure == ReportFailureKind.alreadyPending) {
          model.setReason('Other');
          expect(model.reason, 'Motiu');
        }
      },
    );
  }
  test(
    'Explicit retry can succeed after uncertain result without losing text',
    () async {
      repository.error = StateError('network');
      model.setReason('Motiu');
      await model.submit();
      repository.error = null;
      expect(await model.submit(), isTrue);
      expect(repository.submissions.length, 2);
    },
  );
  test(
    'Dispose during write suppresses late success and notifications',
    () async {
      final repo = FakeReportRepository()..pending = Completer<void>();
      final vm = ReportViewModel(
        target: userTarget(),
        accountId: 'a',
        repository: repo,
      );
      vm.setReason('Motiu');
      var notifications = 0;
      vm.addListener(() => notifications++);
      final task = vm.submit();
      vm.dispose();
      repo.pending!.complete();
      expect(await task, isFalse);
      expect(notifications, 1);
      expect(await vm.submit(), isFalse);
    },
  );
}
