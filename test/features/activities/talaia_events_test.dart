import 'dart:convert';

import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/activities/data/activity_json_mapper.dart';
import 'package:aprop/features/activities/data/http_activity_repository.dart';
import 'package:aprop/features/activities/data/http_activity_map_repository.dart';
import 'package:aprop/features/activities/data/http_enrollment_repository.dart';
import 'package:aprop/features/activities/models/activity.dart';
import 'package:aprop/features/activities/models/activity_category_labels.dart';
import 'package:aprop/features/activities/models/activity_filters.dart';
import 'package:aprop/features/activities/models/activity_start.dart';
import 'package:aprop/features/activities/presentation/formatters/activity_date_formatter.dart';
import 'package:aprop/features/activities/presentation/formatters/activity_location_formatter.dart';
import 'package:aprop/features/activities/models/geo_bounds.dart';
import 'package:aprop/features/activities/models/geo_point.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'backend_event_fixture.dart';
import 'talaia_event_fixture.dart';

void main() {
  test('Talaia takes precedence over official and retains the AProp ID', () {
    final activity = activityFromJson({
      ...talaiaEvent(),
      'creator': 'must-not-be-used',
      'creator-name': 'Not an organizer',
      'has-friends': true,
    });
    expect(activity.source, ActivitySource.external);
    expect(activity.creator, isNull);
    expect(activity.id, '401');
    expect(activity.category, 'Astronomia');
    expect(activity.categories, ['Astronomia', 'Eclipsi']);
    // Talaia populates `place` without a `municipality`: keep venue/place in
    // `directions` (never copy `place` into `municipality`), while card
    // display falls back to `directions` (#356).
    expect(activity.municipality, isEmpty);
    expect(activity.directions, 'Barcelona');
    expect(activityLocationLabel(activity), 'Barcelona');
    expect(activity.imageUrl, isNull);
    expect(activity.imageAsset, isEmpty);
    expect(activity.isCancelled, isFalse);
  });

  test(
    'Reserved namespace, not title or an astronomy label, identifies source',
    () {
      for (final tag in [
        'agenda:categories/astronomic',
        'not-talaia:ambits/astronomic',
        'talaia-not/astronomic',
      ]) {
        final activity = activityFromJson({
          ...talaiaEvent(),
          'categories': [tag],
        });
        expect(activity.source, ActivitySource.culturalAgenda, reason: tag);
      }
      expect(
        activityFromJson({...backendEvent(2), 'is-official': false}).source,
        ActivitySource.community,
      );
      expect(
        activityFromJson({
          ...talaiaEvent(),
          'categories': 'talaia:ambits/astronomic',
        }).source,
        ActivitySource.external,
      );
    },
  );

  for (final (language, label) in [
    ('ca', 'Astronomia'),
    ('es', 'Astronomía'),
    ('en', 'Astronomy'),
  ]) {
    test('Astronomy category translates and filters in $language', () {
      final activity = activityFromJson(talaiaEvent());
      expect(
        localizeActivityCategory(activity.category, languageCode: language),
        label,
      );
      expect(ActivityFilters(categories: [label]).matches(activity), isTrue);
      expect(
        ActivityFilters(categories: ['Música']).matches(activity),
        isFalse,
      );
    });
  }

  test(
    'Compact dates omit the peak; details keep the original UTC wording',
    () {
      final activity = activityFromJson(talaiaEvent());
      expect(activityTimeLabel(activity, short: true), isNull);
      expect(
        formatActivityWhen(activity, includeDayMonth: true),
        'Dissabte 14 de novembre',
      );
      expect(activityTimeLabel(activity), activity.schedule);
      expect(
        formatActivityWhen(activity, includeDate: true),
        contains('21:30 UTC'),
      );
    },
  );

  test('A UTC maximum is not treated as the local activity start', () {
    final activity = activityFromJson(talaiaEvent());
    expect(activityStartTime(activity), isNull);
    expect(activityHasStarted(activity, DateTime(2026, 11, 14, 22)), isFalse);
    expect(activityHasStarted(activity, DateTime(2026, 11, 15)), isTrue);
    final explicitTime = activityFromJson({
      ...talaiaEvent(),
      'start-date': '2026-11-14T18:15:00Z',
    });
    expect(activityStartTime(explicitTime), explicitTime.startsAt);
    expect(explicitTime.startsAt.toUtc(), DateTime.utc(2026, 11, 14, 18, 15));
  });

  test(
    'Catalog, map, detail and personal agenda map the same imported event',
    () async {
      final calls = <String>[];
      final client = ApiClient(
        baseUrl: Uri.parse('https://api.example.test/'),
        idToken: () async => 'test-token',
        client: MockClient((request) async {
          expect(request.headers['Authorization'], 'Bearer test-token');
          calls.add('${request.method} ${request.url.path}');
          final body = request.url.path == '/events/401'
              ? talaiaEvent()
              : [talaiaEvent(), backendEvent(402)];
          return http.Response.bytes(
            utf8.encode(jsonEncode(body)),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      final repository = HttpActivityRepository(
        apiClient: client,
        clock: () => DateTime(2026, 11, 1),
      );
      final map = HttpActivityMapRepository(
        apiClient: client,
        clock: () => DateTime(2026, 11, 1),
      );
      final enrollment = HttpEnrollmentRepository(apiClient: client);
      addTearDown(enrollment.dispose);
      final page = await repository.getActivitiesPage();
      final area = await map.getActivitiesInArea(
        const GeoBounds(
          southWest: GeoPoint(latitude: 40, longitude: 0),
          northEast: GeoPoint(latitude: 43, longitude: 4),
        ),
      );
      final detail = await repository.getActivityById('401');
      final mapDetail = await map.getActivityById('401');
      final agenda = await enrollment.getUserEvents('test-user');
      for (final activity in [
        page.items.first,
        area.first,
        detail!,
        mapDetail!,
        agenda.first,
      ]) {
        expect(activity.source, ActivitySource.external);
        expect(activity.id, '401');
        expect(activity.creator, isNull);
      }
      expect(page.items.last.source, ActivitySource.culturalAgenda);
      expect(area.last.source, ActivitySource.culturalAgenda);
      expect(
        calls,
        containsAll([
          'GET /events',
          'GET /events/map',
          'GET /events/401',
          'GET /users/test-user/events',
        ]),
      );
    },
  );
}
