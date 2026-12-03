import 'dart:async';
import 'dart:convert';

import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/agenda/data/http_google_calendar_export_repository.dart';
import 'package:aprop/features/agenda/models/google_calendar_export.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fake_google_calendar_export_repository.dart';

void main() {
  late FakeGoogleCalendarAuthorizer authorizer;
  late List<http.Request> requests;

  HttpGoogleCalendarExportRepository createRepository(
    Future<http.Response> Function(http.Request request) handler, {
    Duration timeout = const Duration(seconds: 5),
  }) {
    final client = MockClient((request) async {
      requests.add(request);
      return handler(request);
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
    );
  }

  setUp(() {
    authorizer = FakeGoogleCalendarAuthorizer(token: 'ya29.calendar-token');
    requests = [];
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
}
