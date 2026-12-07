import 'dart:async';
import 'dart:convert';

import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/activities/data/activity_json_mapper.dart';
import 'package:aprop/features/activities/data/http_enrollment_repository.dart';
import 'package:aprop/features/activities/models/activity.dart';
import 'package:aprop/features/activities/presentation/view_models/enrollment_view_model.dart';
import 'package:aprop/features/activities/repositories/enrollment_repository.dart';
import 'package:aprop/features/agenda/presentation/view_models/agenda_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fake_activity_repository.dart';
import 'fake_enrollment_repository.dart';
import 'withdrawn_event_fixture.dart';

void main() {
  test(
    'Withdrawn is a distinct state, not cancellation or enrollment removal',
    () {
      final withdrawn = activityFromJson(withdrawnEvent());
      final cancelled = activityFromJson(withdrawnEvent(state: 'Cancelled'));
      final active = activityFromJson(withdrawnEvent(state: 'Active'));
      expect(withdrawn.state, ActivityState.withdrawn);
      expect(withdrawn.isCancelled, isFalse);
      expect(withdrawn.isUnavailable, isTrue);
      expect(cancelled.state, ActivityState.cancelled);
      expect(cancelled.isWithdrawn, isFalse);
      expect(active.isUnavailable, isFalse);
      expect(withdrawn.id, '7');
    },
  );

  test('R7 official imports cannot acquire a withdrawn state', () {
    final official = activityFromJson({
      ...withdrawnEvent(),
      'is-official': true,
    });
    expect(official.state, ActivityState.active);
    expect(official.isWithdrawn, isFalse);
  });

  test('R7 external Talaia imports cannot acquire a moderation state', () {
    final external = activityFromJson({
      ...withdrawnEvent(),
      'is-official': false,
      'categories': ['talaia:ambits/astronomic'],
    });
    expect(external.source, ActivitySource.external);
    expect(external.state, ActivityState.active);
  });

  test('An unknown community state is not silently treated as active', () {
    expect(
      () => activityFromJson(withdrawnEvent(state: 'Unexpected')),
      throwsFormatException,
    );
  });

  test('Terminal state blocks signup and removal while preserving the confirmed signup', () async {
    final repo = FakeEnrollmentRepository()..emit('u', {'7'});
    final vm = EnrollmentViewModel(userId: 'u', repository: repo);
    addTearDown(() async {
      vm.dispose();
      await repo.dispose();
    });
    await vm.load();
    await Future<void>.delayed(Duration.zero);
    vm.markCancelled('7');
    vm.markWithdrawn('7');
    vm.markCancelled('7'); // A stale cancellation cannot override withdrawal.
    expect(vm.stateFor('7'), ActivityState.withdrawn);
    expect(vm.isCancelled('7'), isFalse);
    expect(vm.isEnrolled('7'), isTrue);
    expect(() => vm.withdrawnActivityIds.clear(), throwsUnsupportedError);
    await vm.enroll('7');
    await vm.unenroll('7');
    vm.unenrollLater('7', delay: Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(repo.enrolledRequests, isEmpty);
    expect(repo.unenrolledRequests, isEmpty);
  });

  test(
    'A late cancellation refusal cannot downgrade a confirmed withdrawal',
    () async {
      final pending = Completer<void>();
      final repo = FakeEnrollmentRepository()
        ..onEnroll = (_, _) => pending.future;
      final vm = EnrollmentViewModel(userId: 'u', repository: repo);
      addTearDown(() async {
        vm.dispose();
        await repo.dispose();
      });
      await vm.load();
      await Future<void>.delayed(Duration.zero);
      final signup = vm.enroll('7');
      vm.markWithdrawn('7');
      pending.completeError(const ActivityCancelledFailure());
      await signup;
      expect(vm.stateFor('7'), ActivityState.withdrawn);
      expect(vm.isCancelled('7'), isFalse);
      expect(vm.isWithdrawn('7'), isTrue);
    },
  );

  test(
    'A withdrawal cancels a deferred removal without deleting history',
    () async {
      final repo = FakeEnrollmentRepository()..emit('u', {'7'});
      final vm = EnrollmentViewModel(userId: 'u', repository: repo);
      addTearDown(() async {
        vm.dispose();
        await repo.dispose();
      });
      await vm.load();
      await Future<void>.delayed(Duration.zero);
      vm.unenrollLater('7', delay: const Duration(milliseconds: 1));
      vm.markWithdrawn('7');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      expect(vm.isEnrolled('7'), isTrue);
      expect(repo.unenrolledRequests, isEmpty);
    },
  );

  test(
    'A withdrawn DTO also guards direct signup calls before any HTTP request',
    () async {
      final repo = FakeEnrollmentRepository();
      final vm = EnrollmentViewModel(userId: 'u', repository: repo);
      addTearDown(() async {
        vm.dispose();
        await repo.dispose();
      });
      await vm.load();
      await Future<void>.delayed(Duration.zero);
      await vm.enroll('7', state: ActivityState.withdrawn);
      expect(repo.enrolledRequests, isEmpty);
    },
  );

  for (final state in ['Withdrawn', 'Cancelled']) {
    test(
      'Ambiguous server refusal is resolved from the actual $state detail',
      () async {
        final methods = <String>[];
        final api = ApiClient(
          baseUrl: Uri.parse('https://api.example.test/'),
          idToken: () async => 'token',
          client: MockClient((request) async {
            methods.add('${request.method} ${request.url.path}');
            final body = request.method == 'POST'
                ? {'error': 'event has been canceled'}
                : withdrawnEvent(state: state);
            return http.Response.bytes(
              utf8.encode(jsonEncode(body)),
              request.method == 'POST' ? 400 : 200,
              headers: {'content-type': 'application/json'},
            );
          }),
        );
        addTearDown(api.close);
        final repo = HttpEnrollmentRepository(apiClient: api);
        addTearDown(repo.dispose);
        await expectLater(
          repo.enroll(userId: 'u', activityId: '7'),
          throwsA(
            state == 'Withdrawn'
                ? isA<ActivityWithdrawnFailure>()
                : isA<ActivityCancelledFailure>(),
          ),
        );
        expect(methods, ['POST /events/7/signup', 'GET /events/7']);
      },
    );
  }

  test('A failed state lookup preserves the API error instead of guessing cancellation', () async {
    final api = ApiClient(
      idToken: () async => 'token',
      client: MockClient(
        (request) async => http.Response(
          jsonEncode({'error': 'event has been canceled'}),
          request.method == 'POST' ? 400 : 503,
        ),
      ),
    );
    addTearDown(api.close);
    final repo = HttpEnrollmentRepository(apiClient: api);
    addTearDown(repo.dispose);
    await expectLater(
      repo.enroll(userId: 'u', activityId: '7'),
      throwsA(
        isA<ApiException>().having((e) => e.statusCode, 'original status', 400),
      ),
    );
  });

  test('Withdrawal failure propagates through the shared view model', () async {
    final repo = FakeEnrollmentRepository()
      ..onEnroll = (_, _) async => throw const ActivityWithdrawnFailure();
    final vm = EnrollmentViewModel(userId: 'u', repository: repo);
    addTearDown(() async {
      vm.dispose();
      await repo.dispose();
    });
    await vm.load();
    await Future<void>.delayed(Duration.zero);
    await vm.enroll('7');
    expect(vm.isWithdrawn('7'), isTrue);
    expect(vm.isEnrolled('7'), isFalse);
    expect(vm.errorFor('7'), isNull);
  });

  test('Agenda retains a withdrawn plan but does not ask attendance', () async {
    final activity = activityFromJson(withdrawnEvent());
    final activities = FakeActivityRepository()
      ..findActivity = (_) async => activity;
    final enrolled = FakeEnrollmentRepository()..emit('u', {'7'});
    final agenda = AgendaViewModel(
      userId: 'u',
      enrollmentRepository: enrolled,
      activityRepository: activities,
      now: () => DateTime(2026, 12, 5),
    );
    addTearDown(() async {
      agenda.dispose();
      await enrolled.dispose();
    });
    await agenda.load();
    await Future<void>.delayed(Duration.zero);
    expect(agenda.pastPlans.single.state, ActivityState.withdrawn);
    expect(agenda.startedPlans, isEmpty);
  });
}
