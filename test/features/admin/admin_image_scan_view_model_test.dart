import 'dart:async';

import 'package:aprop/features/admin/models/admin_image_scan.dart';
import 'package:aprop/features/admin/models/admin_moderation_failure.dart';
import 'package:aprop/features/admin/presentation/view_models/admin_image_scan_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'admin_image_fakes.dart';
import 'admin_fakes.dart';

void main() {
  late FakeImageAnalyzer analyzer;
  late FakeImageScans scans;
  late AdminImageScanViewModel vm;
  var current = true;
  setUp(() {
    current = true;
    analyzer = FakeImageAnalyzer();
    scans = FakeImageScans();
    vm = AdminImageScanViewModel(
      analyzer: analyzer,
      repository: scans,
      moderatorId: moderator.id,
      isSessionCurrent: () => current,
    );
  });
  tearDown(() => vm.dispose());
  test('local result is not a verdict until backend confirms, duplicate scan ignored', () async {
    final pending = vm.scan(imageEvent());
    expect(vm.isBusy, true);
    expect(scans.calls, 0);
    expect(await vm.scan(imageEvent()), false);
    expect(analyzer.tasks.length, 1);
    final saved = Completer<dynamic>();
    scans.response = () async => await saved.future;
    analyzer.tasks.single.completer.complete(scanPredictions);
    await Future<void>.delayed(Duration.zero);
    expect(vm.isSaving, true);
    expect(vm.confirmed, null);
    saved.complete(imageEvent(scanned: true, warning: true));
    expect(await pending, true);
    expect(vm.confirmed!.imageWarning, true);
    expect(vm.isBusy, false);
  });
  for (final failure in AdminImageAnalysisFailure.values) {
    test('$failure cannot create a persisted scan', () async {
      final pending = vm.scan(imageEvent());
      analyzer.tasks.single.completer.completeError(failure);
      expect(await pending, false);
      expect(vm.analysisFailure, failure);
      expect(scans.calls, 0);
    });
  }
  test('incomplete or non-finite classifier output is rejected', () async {
    final pending = vm.scan(imageEvent());
    analyzer.tasks.single.completer.complete([
      const AdminImagePrediction('Neutral', double.nan),
    ]);
    expect(await pending, false);
    expect(scans.calls, 0);
    expect(vm.analysisFailure, AdminImageAnalysisFailure.invalidResult);
  });
  test('own events never start an analysis', () async {
    expect(await vm.scan(imageEvent(creator: moderator.id)), false);
    expect(vm.failure, AdminModerationFailure.ownEvent);
    expect(analyzer.tasks, isEmpty);
  });
  test(
    'cancel stops local work and late model completion cannot post',
    () async {
      final pending = vm.scan(imageEvent());
      final task = analyzer.tasks.single;
      vm.cancel();
      task.completer.complete(scanPredictions);
      expect(await pending, false);
      expect(task.cancelled, true);
      expect(vm.isBusy, false);
      expect(scans.calls, 0);
    },
  );
  test('loss of verified session prevents any subsequent write', () async {
    final pending = vm.scan(imageEvent());
    current = false;
    analyzer.tasks.single.completer.complete(scanPredictions);
    expect(await pending, false);
    expect(scans.calls, 0);
  });
  test('disposed analysis is cancelled and cannot write', () async {
    final isolated = AdminImageScanViewModel(
      analyzer: analyzer,
      repository: scans,
      moderatorId: moderator.id,
    );
    final pending = isolated.scan(imageEvent());
    isolated.dispose();
    analyzer.tasks.single.completer.complete(scanPredictions);
    expect(await pending, false);
    expect(scans.calls, 0);
    expect(analyzer.tasks.single.cancelled, true);
  });
  test('image changed conflict never confirms success and can retry', () async {
    scans.response = () async => throw AdminModerationFailure.conflict;
    final pending = vm.scan(imageEvent());
    analyzer.tasks.single.completer.complete(scanPredictions);
    expect(await pending, false);
    expect(vm.failure, AdminModerationFailure.conflict);
    expect(vm.confirmed, null);
    expect(vm.needsRefresh, true);
    expect(await vm.scan(imageEvent()), false);
    vm.resetAfterRefresh();
    scans.response = null;
    final next = vm.scan(imageEvent());
    analyzer.tasks.last.completer.complete(scanPredictions);
    expect(await next, true);
  });
  test(
    'save response after account change is ignored, including its access error',
    () async {
      final saved = Completer<dynamic>();
      scans.response = () async => await saved.future;
      final pending = vm.scan(imageEvent());
      analyzer.tasks.single.completer.complete(scanPredictions);
      await Future<void>.delayed(Duration.zero);
      current = false;
      expect(scans.current!(), false);
      saved.completeError(AdminModerationFailure.forbidden);
      expect(await pending, false);
      expect(vm.failure, null);
      expect(vm.confirmed, null);
    },
  );
  test(
    'unsupported adapter is a recoverable error rather than safe output',
    () async {
      analyzer.error = AdminImageAnalysisFailure.unsupported;
      expect(await vm.scan(imageEvent()), false);
      expect(vm.analysisFailure, AdminImageAnalysisFailure.unsupported);
      expect(scans.calls, 0);
    },
  );
}
