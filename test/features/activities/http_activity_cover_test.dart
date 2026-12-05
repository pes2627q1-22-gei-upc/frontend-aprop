import 'dart:convert';

import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/activities/data/http_activity_repository.dart';
import 'package:aprop/features/activities/models/activity_cover_photo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  HttpActivityRepository repository(
    Future<http.Response> Function(http.Request) handle,
  ) => HttpActivityRepository(
    apiClient: ApiClient(
      idToken: () async => 'token',
      client: MockClient(handle),
    ),
  );

  test(
    '#321: la portada es puja amb POST /events/{id}/image, camp «image»',
    () async {
      late http.Request received;
      final repo = repository((request) async {
        received = request;
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({'event-id': 7, 'image-url': 'https://s3/7.png'}),
          ),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      expect(repo.canUploadCover, isTrue);
      await repo.uploadCover(
        '7',
        ActivityCoverPhoto(bytes: [1, 2, 3], filename: 'meva.png'),
      );

      expect(received.method, 'POST');
      expect(received.url.path, '/events/7/image');
      expect(received.headers['Authorization'], 'Bearer token');
      expect(
        received.headers['content-type'],
        startsWith('multipart/form-data'),
      );
      final body = latin1.decode(received.bodyBytes);
      expect(body, contains('name="image"'));
      expect(body, contains('filename="meva.png"'));
    },
  );

  test('#321: si el servidor no la pot desar, és un error', () async {
    final repo = repository(
      (request) async => http.Response(
        '{"error":"image storage unavailable"}',
        502,
        headers: {'content-type': 'application/json'},
      ),
    );

    expect(
      repo.uploadCover(
        '7',
        ActivityCoverPhoto(bytes: [1], filename: 'meva.jpg'),
      ),
      throwsA(isA<ApiException>()),
    );
  });

  test('Una foto massa gran o d’un altre format no es pot fer servir', () {
    expect(
      () => ActivityCoverPhoto(
        bytes: List.filled(ActivityCoverPhoto.maxBytes + 1, 0),
        filename: 'gran.jpg',
      ),
      throwsA(
        isA<ActivityCoverException>().having(
          (e) => e.problem,
          'problem',
          ActivityCoverProblem.tooBig,
        ),
      ),
    );
    expect(
      () => ActivityCoverPhoto(bytes: [1], filename: 'document.pdf'),
      throwsA(
        isA<ActivityCoverException>().having(
          (e) => e.problem,
          'problem',
          ActivityCoverProblem.wrongFormat,
        ),
      ),
    );
  });
}
