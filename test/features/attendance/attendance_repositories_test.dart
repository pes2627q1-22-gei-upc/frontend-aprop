import 'dart:convert';

import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/attendance/data/http_attendance_repository.dart';
import 'package:aprop/features/attendance/repositories/attendance_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _json(Object? body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json'},
);

void main() {
  group('HTTP', () {
    HttpAttendanceRepository repository(
      Future<http.Response> Function(http.Request) handle,
    ) => HttpAttendanceRepository(
      apiClient: ApiClient(
        idToken: () async => 'token',
        client: MockClient(handle),
      ),
    );

    Map<String, Object?> status(bool? hasAttended, {bool enrolled = true}) => {
      'event-id': 42,
      'is-enrolled': enrolled,
      'has-attended': hasAttended,
      'enrolled-count': 3,
    };

    test('#319: reads the stored answer from the enrollment: went, did not go or not answered', () async {
      final went = repository((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/events/42/enrollment');
        expect(request.headers['Authorization'], 'Bearer token');
        return _json(status(true));
      });
      expect(await went.getAttendance(userId: 'u', activityId: '42'), isTrue);

      // «No hi vaig anar» comes back from the server, on any device.
      final didNotGo = repository((request) async => _json(status(false)));
      expect(
        await didNotGo.getAttendance(userId: 'u', activityId: '42'),
        isFalse,
      );

      final unanswered = repository((request) async => _json(status(null)));
      expect(
        await unanswered.getAttendance(userId: 'u', activityId: '42'),
        isNull,
      );

      final notEnrolled = repository(
        (request) async => _json(status(false, enrolled: false)),
      );
      expect(
        await notEnrolled.getAttendance(userId: 'u', activityId: '42'),
        isNull,
      );
    });

    test('Sends the answer with PATCH, including «No»', () async {
      final bodies = <Object?>[];
      final repo = repository((request) async {
        expect(request.method, 'PATCH');
        expect(request.url.path, '/events/42/enrollment/attendance');
        bodies.add(jsonDecode(request.body));
        return _json({'attendance': null});
      });

      await repo.setAttendance(userId: 'u', activityId: '42', attended: false);
      await repo.setAttendance(userId: 'u', activityId: '42', attended: true);

      expect(bodies, [
        {'attendance': false},
        {'attendance': true},
      ]);
    });

    test('Errors are errors, not «not answered»', () async {
      expect(
        repository((request) async => _json({'error': 'x'}, 500))
            .getAttendance(userId: 'u', activityId: '42'),
        throwsA(isA<ApiException>()),
      );
      // An older server without the field is not «not answered» either.
      expect(
        repository((request) async => _json({'is-enrolled': true}))
            .getAttendance(userId: 'u', activityId: '42'),
        throwsFormatException,
      );
      expect(
        repository((request) async => _json({'has-attended': 'yes'}))
            .getAttendance(userId: 'u', activityId: '42'),
        throwsFormatException,
      );
      expect(
        repository((request) async => _json({'error': 'x'}, 500))
            .setAttendance(userId: 'u', activityId: '42', attended: true),
        throwsA(isA<ApiException>()),
      );
    });

    test('The server’s refusals say why', () async {
      expect(
        repository(
          (request) async => _json({
            'error': 'attendance can only be set once the event has started',
          }, 409),
        ).setAttendance(userId: 'u', activityId: '42', attended: true),
        throwsA(AttendanceFailure.notStarted),
      );
      expect(
        repository(
          (request) async =>
              _json({'error': 'user is not enrolled in the event'}, 404),
        ).setAttendance(userId: 'u', activityId: '42', attended: true),
        throwsA(AttendanceFailure.notEnrolled),
      );
    });
  });
}
