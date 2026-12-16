import 'package:aprop/features/activities/models/activity.dart';

import 'dart:convert';

import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/activities/data/activity_json_mapper.dart';
import 'package:aprop/features/activities/data/http_activity_repository.dart';
import 'package:aprop/features/activities/data/http_enrollment_repository.dart';
import 'package:aprop/features/activities/presentation/view_models/enrollment_view_model.dart';
import 'package:aprop/features/activities/presentation/widgets/enrollment_action.dart';
import 'package:aprop/features/activities/repositories/activity_repository.dart';
import 'package:aprop/features/activities/repositories/enrollment_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'backend_event_fixture.dart';
import 'fake_enrollment_repository.dart';

http.Response _json(Object? body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json'},
);

void main() {
  group('POST /events/{id}/cancel (#46)', () {
    HttpActivityRepository repository(
      Future<http.Response> Function(http.Request) handle,
    ) => HttpActivityRepository(
      apiClient: ApiClient(
        idToken: () async => 'token',
        client: MockClient(handle),
      ),
    );

    test('Cancels with the session token', () async {
      late http.Request received;
      final repo = repository((request) async {
        received = request;
        return _json({
          'event-id': 506,
          'state': 'Cancelled',
          'notified-users': 3,
        });
      });

      await repo.cancelActivity('506');

      expect(received.method, 'POST');
      expect(received.url.path, '/events/506/cancel');
      expect(received.headers['Authorization'], 'Bearer token');
    });

    test('Already cancelled (409 «not active») counts as cancelled', () async {
      final repo = repository(
        (request) async => _json({'error': 'event is not active'}, 409),
      );

      await repo.cancelActivity('506');
    });

    test('The server’s refusals become clear reasons', () async {
      for (final (status, text, expected) in [
        (409, 'event has already finished', ActivityCancelFailure.finished),
        (
          403,
          'only the creator can modify this event',
          ActivityCancelFailure.notAllowed,
        ),
        (422, 'event is invalid', ActivityCancelFailure.notAllowed),
      ]) {
        final repo = repository(
          (request) async => _json({'error': text}, status),
        );
        await expectLater(
          repo.cancelActivity('506'),
          throwsA(expected),
          reason: '$status $text',
        );
      }
    });

    test('Other failures are errors', () async {
      final repo = repository((request) async => _json({'error': 'x'}, 500));

      expect(repo.cancelActivity('506'), throwsA(isA<ApiException>()));
    });
  });

  test('Nobody can join a cancelled activity', () async {
    final enrollments = FakeEnrollmentRepository();
    addTearDown(enrollments.dispose);
    final model = EnrollmentViewModel(userId: 'u', repository: enrollments);
    addTearDown(model.dispose);
    await model.load();

    model.markCancelled('a1');
    await model.enroll('a1');

    expect(model.isCancelled('a1'), isTrue);
    expect(enrollments.enrolledRequests, isEmpty);
  });

  group('#320: el servidor diu quines activitats estan cancel·lades', () {
    test('Distingeix Cancelled de Withdrawn; Active o sense estat no estan cancel·lats', () {
      Map<String, Object?> event(String? state) => {
        ...backendEvent(7),
        'is-official': false,
        'state': state,
      };
      expect(activityFromJson(event('Cancelled')).isCancelled, isTrue);
      expect(activityFromJson(event('Withdrawn')).isCancelled, isFalse);
      expect(activityFromJson(event('Withdrawn')).isWithdrawn, isTrue);
      expect(activityFromJson(event('Active')).isCancelled, isFalse);
      expect(activityFromJson(event(null)).isCancelled, isFalse);
      expect(activityFromJson(backendEvent(7)).isCancelled, isFalse);
    });

    test('Apuntar-se a una cancel·lada (400) ho diu; altres 400 no', () async {
      HttpEnrollmentRepository repository(String error) =>
          HttpEnrollmentRepository(
            apiClient: ApiClient(
              idToken: () async => 'token',
              client: MockClient(
                (request) async => request.method == 'GET'
                    ? _json({
                        ...backendEvent(7),
                        'is-official': false,
                        'state': 'Cancelled',
                      })
                    : _json({'error': error}, 400),
              ),
            ),
          );

      await expectLater(
        repository('event has been canceled')
            .enroll(userId: 'u', activityId: '7'),
        throwsA(isA<ActivityCancelledFailure>()),
      );
      await expectLater(
        repository('invalid event id').enroll(userId: 'u', activityId: '7'),
        throwsA(isA<ApiException>()),
      );
    });

    test(
      'Si el servidor la rebutja per cancel·lada, passa a «Cancel·lada»',
      () async {
        final enrollments = FakeEnrollmentRepository()
          ..onEnroll = (_, _) async => throw const ActivityCancelledFailure();
        addTearDown(enrollments.dispose);
        final model = EnrollmentViewModel(userId: 'u', repository: enrollments);
        addTearDown(model.dispose);
        await model.load();
        await Future<void>.delayed(Duration.zero);

        await model.enroll('7');

        expect(model.isCancelled('7'), isTrue);
        expect(model.errorFor('7'), isNull);
        expect(model.isEnrolled('7'), isFalse);
      },
    );

    testWidgets('Una activitat que arriba cancel·lada no deixa apuntar-s’hi', (
      tester,
    ) async {
      final enrollments = FakeEnrollmentRepository();
      addTearDown(enrollments.dispose);
      final model = EnrollmentViewModel(userId: 'u', repository: enrollments);
      addTearDown(model.dispose);
      await model.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: EnrollmentAction(
              viewModel: model,
              activityId: '7',
              activityTitle: 'Concert',
              state: ActivityState.cancelled,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Cancel·lada'), findsOneWidget);
      expect(find.text('M’hi apunto'), findsNothing);
      await tester.tap(find.text('Cancel·lada'));
      await tester.pumpAndSettle();
      expect(enrollments.enrolledRequests, isEmpty);
    });
  });
}
