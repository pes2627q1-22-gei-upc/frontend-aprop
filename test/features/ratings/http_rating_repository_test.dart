import 'dart:convert';

import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/ratings/data/http_rating_repository.dart';
import 'package:aprop/features/ratings/models/already_rated_exception.dart';
import 'package:aprop/features/ratings/models/rating_not_found_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('posts {score} to /events/{id}/ratings', () async {
    late http.Request sent;
    final repository = HttpRatingRepository(
      apiClient: ApiClient(
        idToken: () async => 'token',
        client: MockClient((request) async {
          sent = request;
          return http.Response('{}', 201);
        }),
      ),
    );

    await repository.rate(userId: 'u', activityId: '7', score: 4);

    expect(sent.method, 'POST');
    expect(sent.url.path, '/events/7/ratings');
    expect(jsonDecode(sent.body), {'score': 4});
    expect(sent.headers['Authorization'], 'Bearer token');
  });

  test('maps 409 Conflict to AlreadyRatedException', () async {
    final repository = HttpRatingRepository(
      apiClient: ApiClient(
        client: MockClient((request) async => http.Response('{}', 409)),
      ),
    );

    await expectLater(
      repository.rate(userId: 'u', activityId: '7', score: 4),
      throwsA(isA<AlreadyRatedException>()),
    );
  });

  test('rethrows other HTTP errors such as 403', () async {
    final repository = HttpRatingRepository(
      apiClient: ApiClient(
        client: MockClient((request) async => http.Response('{}', 403)),
      ),
    );

    await expectLater(
      repository.rate(userId: 'u', activityId: '7', score: 4),
      throwsA(
        isA<ApiException>().having((e) => e.statusCode, 'statusCode', 403),
      ),
    );
  });

  test('rejects scores outside 1-5 without calling the server', () async {
    var calls = 0;
    final repository = HttpRatingRepository(
      apiClient: ApiClient(
        client: MockClient((request) async {
          calls++;
          return http.Response('{}', 201);
        }),
      ),
    );

    await expectLater(
      repository.rate(userId: 'u', activityId: '7', score: 6),
      throwsRangeError,
    );
    expect(calls, 0);
  });

  HttpRatingRepository repositoryFor(
    int status, [
    void Function(http.Request)? onRequest,
  ]) {
    return HttpRatingRepository(
      apiClient: ApiClient(
        idToken: () async => 'token',
        client: MockClient((request) async {
          onRequest?.call(request);
          return http.Response(status == 204 ? '' : '{}', status);
        }),
      ),
    );
  }

  test('puts {score} to /events/{id}/ratings/me', () async {
    late http.Request sent;
    await repositoryFor(
      200,
      (r) => sent = r,
    ).updateRating(userId: 'u', activityId: '7', score: 2);

    expect(sent.method, 'PUT');
    expect(sent.url.path, '/events/7/ratings/me');
    expect(jsonDecode(sent.body), {'score': 2});
    expect(sent.headers['Authorization'], 'Bearer token');
  });

  test('deletes /events/{id}/ratings/me and accepts 204', () async {
    late http.Request sent;
    await repositoryFor(
      204,
      (r) => sent = r,
    ).deleteRating(userId: 'u', activityId: '7');

    expect(sent.method, 'DELETE');
    expect(sent.url.path, '/events/7/ratings/me');
  });

  test('maps 404 on edit and delete to RatingNotFoundException', () async {
    await expectLater(
      repositoryFor(404).updateRating(userId: 'u', activityId: '7', score: 2),
      throwsA(isA<RatingNotFoundException>()),
    );
    await expectLater(
      repositoryFor(404).deleteRating(userId: 'u', activityId: '7'),
      throwsA(isA<RatingNotFoundException>()),
    );
  });

  test('rethrows other errors on edit and delete', () async {
    await expectLater(
      repositoryFor(401).deleteRating(userId: 'u', activityId: '7'),
      throwsA(
        isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
      ),
    );
  });

  test('rejects an invalid score on edit without calling the server', () async {
    var calls = 0;
    await expectLater(
      repositoryFor(
        200,
        (_) => calls++,
      ).updateRating(userId: 'u', activityId: '7', score: 0),
      throwsRangeError,
    );
    expect(calls, 0);
  });

  group('Valoració de l’organitzador/a (Issue #374)', () {
    late List<String> calls;
    late Map<String, int> statuses;

    HttpRatingRepository repository() => HttpRatingRepository(
      apiClient: ApiClient(
        idToken: () async => 'token',
        client: MockClient((request) async {
          final call = '${request.method} ${request.url.path}';
          calls.add(
            request.body.isEmpty ? call : '$call ${jsonDecode(request.body)}',
          );
          return http.Response('{}', statuses[call] ?? 200);
        }),
      ),
    );

    setUp(() {
      calls = [];
      statuses = {};
    });

    test('rating a community activity also rates its creator', () async {
      await repository().rate(
        userId: 'u',
        activityId: '7',
        score: 4,
        includeOrganizer: true,
      );

      expect(calls, [
        'POST /events/7/ratings {score: 4}',
        'POST /events/7/creator/ratings {score: 4}',
      ]);
    });

    test('without the organizer only the activity is rated', () async {
      await repository().rate(userId: 'u', activityId: '7', score: 4);

      expect(calls, ['POST /events/7/ratings {score: 4}']);
    });

    test('a retry finishes the creator rating even if the activity one is '
        'already stored', () async {
      statuses['POST /events/7/ratings'] = 409;

      await expectLater(
        repository().rate(
          userId: 'u',
          activityId: '7',
          score: 4,
          includeOrganizer: true,
        ),
        throwsA(isA<AlreadyRatedException>()),
      );
      expect(calls.last, 'POST /events/7/creator/ratings {score: 4}');
    });

    test('a creator already rated is not an error', () async {
      statuses['POST /events/7/creator/ratings'] = 409;

      await repository().rate(
        userId: 'u',
        activityId: '7',
        score: 4,
        includeOrganizer: true,
      );
    });

    test('a failed creator rating is reported', () async {
      statuses['POST /events/7/creator/ratings'] = 500;

      await expectLater(
        repository().rate(
          userId: 'u',
          activityId: '7',
          score: 4,
          includeOrganizer: true,
        ),
        throwsA(isA<ApiException>()),
      );
    });

    test('editing updates both, creating the creator one if missing', () async {
      statuses['PUT /events/7/creator/ratings/me'] = 404;

      await repository().updateRating(
        userId: 'u',
        activityId: '7',
        score: 2,
        includeOrganizer: true,
      );

      expect(calls, [
        'PUT /events/7/ratings/me {score: 2}',
        'PUT /events/7/creator/ratings/me {score: 2}',
        'POST /events/7/creator/ratings {score: 2}',
      ]);
    });

    test('deleting removes both; a missing creator rating is fine', () async {
      statuses['DELETE /events/7/creator/ratings/me'] = 404;

      await repository().deleteRating(
        userId: 'u',
        activityId: '7',
        includeOrganizer: true,
      );

      expect(calls, [
        'DELETE /events/7/ratings/me',
        'DELETE /events/7/creator/ratings/me',
      ]);
    });
  });
}
