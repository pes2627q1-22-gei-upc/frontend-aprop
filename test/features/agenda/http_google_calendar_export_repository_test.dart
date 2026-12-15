import 'dart:async';
import 'dart:convert';

import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/agenda/data/http_google_calendar_export_repository.dart';
import 'package:aprop/core/calendar_export/google_calendar_export.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fake_google_calendar_export_repository.dart';

void main() {
  late FakeGoogleCalendarAuthorizer authorizer;
  late List<http.Request> requests;
  late List<http.Request> googleRequests;

  HttpGoogleCalendarExportRepository createRepository(
    Future<http.Response> Function(http.Request request) handler, {
    Future<http.Response> Function(http.Request request)? googleHandler,
    Duration timeout = const Duration(seconds: 5),
    DateTime Function()? now,
  }) {
    final client = MockClient((request) async {
      requests.add(request);
      return handler(request);
    });
    final googleClient = MockClient((request) async {
      googleRequests.add(request);
      if (googleHandler != null) return googleHandler(request);
      return http.Response('{}', 200);
    });
    final apiClient = ApiClient(
      baseUrl: Uri.parse('https://api.example.com'),
      idToken: () async => 'firebase-id-token',
      client: client,
      timeout: timeout,
    );
    return HttpGoogleCalendarExportRepository(
      apiClient: apiClient,
      authorizer: authorizer,
      googleCalendarClient: googleClient,
      googleCalendarTimeout: timeout,
      now: now ?? () => DateTime(2026, 9, 1, 12, 0),
    );
  }

  setUp(() {
    authorizer = FakeGoogleCalendarAuthorizer(token: 'ya29.calendar-token');
    requests = [];
    googleRequests = [];
  });

  test(
    'Posts access-token and parses exported, skipped and optional failed',
    () async {
      final repository = createRepository((request) async {
        return http.Response(
          jsonEncode({'exported': 3, 'skipped': 1}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final result = await repository.exportAgenda();

      expect(
        result,
        const GoogleCalendarExportResult(exported: 3, skipped: 1, failed: 0),
      );
      expect(authorizer.requestCount, 1);
      expect(authorizer.clearedTokens, isEmpty);
      expect(requests, hasLength(1));
      final request = requests.single;
      expect(request.method, 'POST');
      expect(
        request.url,
        Uri.parse('https://api.example.com/users/me/agenda/export-google'),
      );
      expect(request.headers['Authorization'], 'Bearer firebase-id-token');
      expect(request.headers['Content-Type'], startsWith('application/json'));
      expect(jsonDecode(request.body), {'access-token': 'ya29.calendar-token'});

      final withFailed = createRepository((request) async {
        return http.Response(
          jsonEncode({'exported': 2, 'skipped': 1, 'failed': 4}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      expect(
        await withFailed.exportAgenda(),
        const GoogleCalendarExportResult(exported: 2, skipped: 1, failed: 4),
      );
    },
  );

  test(
    'Returns null and skips backend call when OAuth consent is cancelled',
    () async {
      authorizer.token = null;
      final repository = createRepository(
        (_) async => http.Response('{}', 200),
      );

      final result = await repository.exportAgenda();

      expect(result, isNull);
      expect(requests, isEmpty);
      expect(authorizer.clearedTokens, isEmpty);
    },
  );

  test(
    'Throws authorizationFailed and skips backend call on empty token',
    () async {
      authorizer.token = '   ';
      final repository = createRepository(
        (_) async => http.Response('{}', 200),
      );

      await expectLater(
        repository.exportAgenda(),
        throwsA(
          isA<GoogleCalendarExportException>().having(
            (e) => e.code,
            'code',
            GoogleCalendarExportErrorCode.authorizationFailed,
          ),
        ),
      );
      expect(requests, isEmpty);
    },
  );

  test('Maps HTTP 400 to invalidRequest and clears cached token', () async {
    final repository = createRepository(
      (_) async => http.Response(
        jsonEncode({'error': 'invalid access-token'}),
        400,
        headers: {'content-type': 'application/json'},
      ),
    );

    await expectLater(
      repository.exportAgenda(),
      throwsA(
        isA<GoogleCalendarExportException>().having(
          (e) => e.code,
          'code',
          GoogleCalendarExportErrorCode.invalidRequest,
        ),
      ),
    );
    expect(authorizer.clearedTokens, ['ya29.calendar-token']);
  });

  test(
    'Maps ambiguous HTTP 401 to rejected Google token and clears it',
    () async {
      final repository = createRepository(
        (_) async => http.Response(
          jsonEncode({'error': 'expired token'}),
          401,
          headers: {'content-type': 'application/json'},
        ),
      );

      await expectLater(
        repository.exportAgenda(),
        throwsA(
          isA<GoogleCalendarExportException>().having(
            (e) => e.code,
            'code',
            GoogleCalendarExportErrorCode.unauthorized,
          ),
        ),
      );
      expect(authorizer.clearedTokens, ['ya29.calendar-token']);
    },
  );

  test('Clears the token when the body says google token rejected', () async {
    final repository = createRepository(
      (_) async => http.Response(
        jsonEncode({'error': 'google token rejected'}),
        401,
        headers: {'content-type': 'application/json'},
      ),
    );

    await expectLater(
      repository.exportAgenda(),
      throwsA(
        isA<GoogleCalendarExportException>().having(
          (e) => e.code,
          'code',
          GoogleCalendarExportErrorCode.unauthorized,
        ),
      ),
    );
    expect(authorizer.clearedTokens, ['ya29.calendar-token']);
  });

  test('Keeps the Google token when Firebase rejects the session', () async {
    final repository = createRepository(
      (_) async => http.Response(
        jsonEncode({'error': 'invalid token'}),
        401,
        headers: {'content-type': 'application/json'},
      ),
    );

    await expectLater(
      repository.exportAgenda(),
      throwsA(
        isA<GoogleCalendarExportException>().having(
          (e) => e.code,
          'code',
          GoogleCalendarExportErrorCode.sessionExpired,
        ),
      ),
    );
    expect(authorizer.clearedTokens, isEmpty);
  });

  test(
    'Preserves 401 error even when clearing the local token cache fails',
    () async {
      authorizer.onClear = (_) async => throw StateError('cache error');
      final repository = createRepository((_) async => http.Response('', 401));

      await expectLater(
        repository.exportAgenda(),
        throwsA(
          isA<GoogleCalendarExportException>().having(
            (e) => e.code,
            'code',
            GoogleCalendarExportErrorCode.unauthorized,
          ),
        ),
      );
      expect(authorizer.clearedTokens, ['ya29.calendar-token']);
    },
  );

  test(
    'Maps HTTP 502 to googleUnavailable without clearing cached token',
    () async {
      final repository = createRepository(
        (_) async => http.Response(
          jsonEncode({'error': 'google calendar upstream failed'}),
          502,
          headers: {'content-type': 'application/json'},
        ),
      );

      await expectLater(
        repository.exportAgenda(),
        throwsA(
          isA<GoogleCalendarExportException>().having(
            (e) => e.code,
            'code',
            GoogleCalendarExportErrorCode.googleUnavailable,
          ),
        ),
      );
      expect(authorizer.clearedTokens, isEmpty);
    },
  );

  test('Maps network and timeout errors to network', () async {
    final networkRepository = createRepository(
      (_) async => throw http.ClientException('offline'),
    );
    await expectLater(
      networkRepository.exportAgenda(),
      throwsA(
        isA<GoogleCalendarExportException>().having(
          (e) => e.code,
          'code',
          GoogleCalendarExportErrorCode.network,
        ),
      ),
    );

    final timeoutRepository = createRepository(
      (_) => Completer<http.Response>().future,
      timeout: const Duration(milliseconds: 10),
    );
    await expectLater(
      timeoutRepository.exportAgenda(),
      throwsA(
        isA<GoogleCalendarExportException>().having(
          (e) => e.code,
          'code',
          GoogleCalendarExportErrorCode.network,
        ),
      ),
    );
  });

  test(
    'Maps malformed payloads and unexpected HTTP codes to unexpected',
    () async {
      for (final body in [
        '[]',
        jsonEncode({'exported': '2', 'skipped': 0}),
        jsonEncode({'exported': -1, 'skipped': 0}),
        jsonEncode({'exported': 1}),
        jsonEncode({'exported': 1, 'skipped': 0, 'failed': -1}),
        jsonEncode({'exported': 1, 'skipped': 0, 'failed': '1'}),
      ]) {
        final repository = createRepository(
          (_) async => http.Response(body, 200),
        );
        await expectLater(
          repository.exportAgenda(),
          throwsA(
            isA<GoogleCalendarExportException>().having(
              (e) => e.code,
              'code',
              GoogleCalendarExportErrorCode.unexpected,
            ),
          ),
        );
      }

      final serverErrorRepository = createRepository(
        (_) async => http.Response(jsonEncode({'error': 'boom'}), 500),
      );
      await expectLater(
        serverErrorRepository.exportAgenda(),
        throwsA(
          isA<GoogleCalendarExportException>().having(
            (e) => e.code,
            'code',
            GoogleCalendarExportErrorCode.unexpected,
          ),
        ),
      );
    },
  );

  test('Propagates authorizer GoogleCalendarExportException and wraps unknown ones', () async {
    authorizer.onRequest = () async =>
        throw const GoogleCalendarExportException(
          GoogleCalendarExportErrorCode.unavailable,
        );
    final repository = createRepository((_) async => http.Response('{}', 200));
    await expectLater(
      repository.exportAgenda(),
      throwsA(
        isA<GoogleCalendarExportException>().having(
          (e) => e.code,
          'code',
          GoogleCalendarExportErrorCode.unavailable,
        ),
      ),
    );

    authorizer.onRequest = () async => throw StateError('sdk crash');
    await expectLater(
      repository.exportAgenda(),
      throwsA(
        isA<GoogleCalendarExportException>().having(
          (e) => e.code,
          'code',
          GoogleCalendarExportErrorCode.authorizationFailed,
        ),
      ),
    );
    expect(requests, isEmpty);
  });

  group('Automatic single-event sync', () {
    final sampleEvent = GoogleCalendarEventData(
      userId: '550E8400-E29B-41D4-A716-446655440000',
      activityId: '42',
      title: 'Jazz al parc',
      startsAt: DateTime(2026, 9, 26, 19, 30),
      endsAt: DateTime(2026, 9, 27, 21, 0),
      description: 'Concert a l’aire lliure',
      location: 'Parc de la Ciutadella, Barcelona',
    );

    test('googleCalendarDeterministicEventId normalizes userId and matches pinned Go backend SHA-256 vector', () {
      // Pinned against api-aprop internal/services/calendar_export_service:
      // "aprop" + hex(sha256("550e8400-e29b-41d4-a716-446655440000:42")).
      const expectedGoEventId =
          'aprop1764b0cf96dd8c8856d5dd976f1ffa60cebb5c8506f7f07480de121d0ac7b747';
      final idUpper = googleCalendarDeterministicEventId(
        userId: '550E8400-E29B-41D4-A716-446655440000',
        activityId: '42',
      );
      final idLower = googleCalendarDeterministicEventId(
        userId: '550e8400-e29b-41d4-a716-446655440000',
        activityId: '42',
      );
      expect(idUpper, expectedGoEventId);
      expect(idLower, expectedGoEventId);
      expect(idUpper.length, 69); // 'aprop' + 64 lowercase hex chars
      expect(RegExp(r'^aprop[0-9a-f]{64}$').hasMatch(idUpper), isTrue);
    });

    test(
      'syncEnrolledEvent creates an all-day event using silent OAuth token',
      () async {
        final repository = createRepository(
          (_) async => http.Response('{}', 200),
          googleHandler: (_) async => http.Response('{"id":"ok"}', 200),
        );

        final synced = await repository.syncEnrolledEvent(sampleEvent);

        expect(synced, isTrue);
        expect(authorizer.interactiveCalls, [false]);
        expect(requests, isEmpty);
        expect(googleRequests, hasLength(1));
        final req = googleRequests.single;
        expect(req.method, 'POST');
        expect(
          req.url,
          Uri.parse(
            'https://www.googleapis.com/calendar/v3/calendars/primary/events',
          ),
        );
        expect(req.headers['Authorization'], 'Bearer ya29.calendar-token');
        final expectedId = googleCalendarDeterministicEventId(
          userId: sampleEvent.userId,
          activityId: sampleEvent.activityId,
        );
        expect(jsonDecode(req.body), {
          'id': expectedId,
          'summary': 'Jazz al parc',
          'description': 'Concert a l’aire lliure',
          'location': 'Parc de la Ciutadella, Barcelona',
          'start': {'date': '2026-09-26'},
          'end': {'date': '2026-09-28'},
        });
      },
    );

    test('syncEnrolledEvent restores or updates via PUT confirmed when POST returns 409', () async {
      var call = 0;
      final repository = createRepository(
        (_) async => http.Response('{}', 200),
        googleHandler: (req) async {
          call++;
          if (call == 1) return http.Response('duplicate', 409);
          return http.Response('{"status":"confirmed"}', 200);
        },
      );

      final synced = await repository.syncEnrolledEvent(sampleEvent);

      expect(synced, isTrue);
      expect(googleRequests, hasLength(2));
      expect(googleRequests[0].method, 'POST');
      expect(googleRequests[1].method, 'PUT');
      final expectedId = googleCalendarDeterministicEventId(
        userId: sampleEvent.userId,
        activityId: sampleEvent.activityId,
      );
      expect(
        googleRequests[1].url,
        Uri.parse(
          'https://www.googleapis.com/calendar/v3/calendars/primary/events/$expectedId',
        ),
      );
      final body = jsonDecode(googleRequests[1].body) as Map<String, Object?>;
      expect(body['status'], 'confirmed');
    });

    test(
      'syncEnrolledEvent skips past activities without calling Google',
      () async {
        final pastEvent = GoogleCalendarEventData(
          userId: sampleEvent.userId,
          activityId: '99',
          title: 'Old concert',
          startsAt: DateTime(2026, 8, 10),
        );
        final repository = createRepository(
          (_) async => http.Response('{}', 200),
        );

        final synced = await repository.syncEnrolledEvent(pastEvent);

        expect(synced, isTrue);
        expect(authorizer.requestCount, 0);
        expect(googleRequests, isEmpty);
      },
    );

    test(
      'syncEnrolledEvent clears stale token on 401 and retries silently once',
      () async {
        var tokenCall = 0;
        authorizer.onRequestWithMode = (interactive) async {
          expect(interactive, isFalse);
          tokenCall++;
          return tokenCall == 1 ? 'ya29.stale' : 'ya29.fresh';
        };
        var googleCall = 0;
        final repository = createRepository(
          (_) async => http.Response('{}', 200),
          googleHandler: (_) async {
            googleCall++;
            return googleCall == 1
                ? http.Response('unauthorized', 401)
                : http.Response('{}', 200);
          },
        );

        final synced = await repository.syncEnrolledEvent(sampleEvent);

        expect(synced, isTrue);
        expect(authorizer.clearedTokens, ['ya29.stale']);
        expect(googleRequests, hasLength(2));
        expect(googleRequests[1].headers['Authorization'], 'Bearer ya29.fresh');
      },
    );

    test('syncEnrolledEvent returns false when silent token is unavailable or stays 401', () async {
      authorizer.silentToken = null;
      final noTokenRepo = createRepository(
        (_) async => http.Response('{}', 200),
      );
      expect(await noTokenRepo.syncEnrolledEvent(sampleEvent), isFalse);
      expect(googleRequests, isEmpty);

      authorizer.silentToken = 'ya29.revoked';
      final revokedRepo = createRepository(
        (_) async => http.Response('{}', 200),
        googleHandler: (_) async => http.Response('unauthorized', 401),
      );
      expect(await revokedRepo.syncEnrolledEvent(sampleEvent), isFalse);
      expect(authorizer.clearedTokens, ['ya29.revoked', 'ya29.revoked']);
    });

    test('removeUnenrolledEvent sends DELETE and treats 204, 404 and 410 as success', () async {
      for (final status in [204, 404, 410]) {
        googleRequests.clear();
        final repository = createRepository(
          (_) async => http.Response('{}', 200),
          googleHandler: (_) async => http.Response('', status),
        );

        final removed = await repository.removeUnenrolledEvent(
          userId: sampleEvent.userId,
          activityId: sampleEvent.activityId,
        );

        expect(removed, isTrue);
        expect(googleRequests, hasLength(1));
        final req = googleRequests.single;
        expect(req.method, 'DELETE');
        final expectedId = googleCalendarDeterministicEventId(
          userId: sampleEvent.userId,
          activityId: sampleEvent.activityId,
        );
        expect(
          req.url,
          Uri.parse(
            'https://www.googleapis.com/calendar/v3/calendars/primary/events/$expectedId',
          ),
        );
        expect(req.headers['Authorization'], 'Bearer ya29.calendar-token');
      }
    });

    test(
      'removeUnenrolledEvent maps network and 500 errors to typed exceptions',
      () async {
        final offlineRepo = createRepository(
          (_) async => http.Response('{}', 200),
          googleHandler: (_) async => throw http.ClientException('offline'),
        );
        await expectLater(
          offlineRepo.removeUnenrolledEvent(
            userId: sampleEvent.userId,
            activityId: sampleEvent.activityId,
          ),
          throwsA(
            isA<GoogleCalendarExportException>().having(
              (e) => e.code,
              'code',
              GoogleCalendarExportErrorCode.network,
            ),
          ),
        );

        final serverErrorRepo = createRepository(
          (_) async => http.Response('{}', 200),
          googleHandler: (_) async => http.Response('err', 500),
        );
        await expectLater(
          serverErrorRepo.removeUnenrolledEvent(
            userId: sampleEvent.userId,
            activityId: sampleEvent.activityId,
          ),
          throwsA(
            isA<GoogleCalendarExportException>().having(
              (e) => e.code,
              'code',
              GoogleCalendarExportErrorCode.googleUnavailable,
            ),
          ),
        );
      },
    );
  });
}
