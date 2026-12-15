import 'dart:convert';

import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/activities/data/activity_json_mapper.dart';
import 'package:aprop/features/activities/data/http_activity_repository.dart';
import 'package:aprop/features/activities/models/activity.dart';
import 'package:aprop/features/activities/models/new_activity.dart';
import 'package:aprop/features/activities/presentation/formatters/activity_date_formatter.dart';
import 'package:aprop/features/activities/presentation/screens/activity_details_screen.dart';
import 'package:aprop/features/activities/presentation/view_models/enrollment_view_model.dart';
import 'package:aprop/features/activities/presentation/widgets/activity_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'backend_event_fixture.dart';
import 'fake_activity_repository.dart';
import 'fake_enrollment_repository.dart';

void main() {
  const creator = ActivityCreator(name: 'Maria', isFriend: false);

  NewActivity draft({
    required DateTime startsAt,
    DateTime? endsAt,
    String? schedule,
  }) => NewActivity(
    title: 'Concert de prova',
    description: 'Amb hora d’inici.',
    categories: const ['Música'],
    startsAt: startsAt,
    endsAt: endsAt,
    schedule: schedule,
    imageAsset: '',
    creator: creator,
  );

  Map<String, Object?> event({
    required String start,
    String? end,
    bool official = false,
    String schedule = '',
  }) => {
    ...backendEvent(7),
    'is-official': official,
    'title': 'Concert de prova',
    'start-date': start,
    'end-date': ?end,
    'schedule': schedule,
    'creator': '8c2a7f0e-0000-4000-8000-000000000001',
    'creator-name': 'Maria',
  };

  test('Creating an activity sends the chosen start and end as UTC', () {
    final startsAt = DateTime(2027, 1, 15, 18, 30);
    final endsAt = DateTime(2027, 1, 15, 21);
    final json = newActivityToJson(draft(startsAt: startsAt, endsAt: endsAt));

    expect(json['start-date'], startsAt.toUtc().toIso8601String());
    expect(json['end-date'], endsAt.toUtc().toIso8601String());
    expect(json['start-date'], isNot(contains('T00:00:00')));
  });

  test('Creating an activity without an end time omits end-date and keeps schedule', () {
    final startsAt = DateTime(2027, 1, 15, 19);
    final json = newActivityToJson(
      draft(startsAt: startsAt, schedule: '19.00 h · Obertura de portes'),
    );

    expect(json['start-date'], startsAt.toUtc().toIso8601String());
    expect(json.containsKey('end-date'), isFalse);
    expect(json['schedule'], '19.00 h · Obertura de portes');
  });

  test('Creating an activity with end equal to start omits end-date', () {
    final startsAt = DateTime(2027, 1, 15, 19);
    final json = newActivityToJson(draft(startsAt: startsAt, endsAt: startsAt));

    expect(json['start-date'], startsAt.toUtc().toIso8601String());
    expect(json.containsKey('end-date'), isFalse);
  });

  test('A null end-date in the response stays null on the activity', () {
    final startsAt = DateTime(2027, 1, 15, 19);
    final sent = newActivityToJson(
      draft(startsAt: startsAt, schedule: '19.00 h · Durada: 1 h'),
    );
    final activity = activityFromJson({
      ...event(
        start: sent['start-date']! as String,
        schedule: sent['schedule']! as String,
      ),
      'end-date': null,
    });

    expect(activity.startsAt, startsAt);
    expect(activity.endsAt, isNull);
    expect(activity.schedule, '19.00 h · Durada: 1 h');
  });

  test('A zero end-date in the response maps to null endsAt', () {
    final startsAt = DateTime(2027, 1, 15, 19);
    final sent = newActivityToJson(
      draft(startsAt: startsAt, schedule: '19.00 h · Durada: 1 h'),
    );
    final activity = activityFromJson(
      event(
        start: sent['start-date']! as String,
        end: '0001-01-01T00:00:00Z',
        schedule: sent['schedule']! as String,
      ),
    );

    expect(activity.startsAt, startsAt);
    expect(activity.endsAt, isNull);
    expect(activity.schedule, '19.00 h · Durada: 1 h');
  });

  test('A full timestamp is read back as the same local hour', () {
    final startsAt = DateTime(2027, 1, 15, 18);
    final endsAt = DateTime(2027, 1, 15, 20, 30);
    final sent = newActivityToJson(draft(startsAt: startsAt, endsAt: endsAt));
    final activity = activityFromJson(
      event(
        start: sent['start-date']! as String,
        end: sent['end-date']! as String,
      ),
    );

    expect(activity.startsAt, startsAt);
    expect(activity.endsAt, endsAt);
  });

  test('2027-01-15T18:00:00Z keeps the instant and a local hour', () {
    final activity = activityFromJson(
      event(start: '2027-01-15T18:00:00Z', end: '2027-01-15T20:30:00Z'),
    );

    expect(activity.startsAt.toUtc(), DateTime.utc(2027, 1, 15, 18));
    expect(activity.endsAt!.toUtc(), DateTime.utc(2027, 1, 15, 20, 30));
    expect(
      activity.startsAt.hour != 0 || activity.startsAt.minute != 0,
      isTrue,
    );
    expect(
      formatActivityWhen(activity, includeDayMonth: true),
      isNot(contains('Data no informada')),
    );
    expect(
      formatActivityWhen(activity, includeDate: true),
      contains(formatActivityTime(activity.startsAt)),
    );
    expect(
      formatActivityEndLabel(activity.endsAt!),
      contains(formatActivityTime(activity.endsAt!)),
    );
  });

  test('Official midnight and date-only values stay a day without an hour', () {
    final midnight = activityFromJson(
      event(start: '2027-01-15T00:00:00Z', official: true),
    );
    final dateOnly = activityFromJson(
      event(start: '2027-01-15', official: true),
    );

    expect(midnight.startsAt, DateTime(2027, 1, 15));
    expect(dateOnly.startsAt, DateTime(2027, 1, 15));
    expect(midnight.startsAt.hour, 0);
    expect(midnight.startsAt.minute, 0);
    final label = formatActivityWhen(midnight, includeDayMonth: true);
    expect(label, isNot(contains('Data no informada')));
    expect(label, isNot(contains('·')));
    expect(label, isNot(contains('01.00')));
  });

  test('An empty schedule still shows the real local hour', () {
    final activity = activityFromJson(event(start: '2027-01-15T18:00:00Z'));

    expect(activity.schedule, isNull);
    final card = formatActivityWhen(activity, includeDayMonth: true);
    final details = formatActivityWhen(activity, includeDate: true);
    expect(card, contains(formatActivityTime(activity.startsAt)));
    expect(details, contains(formatActivityTime(activity.startsAt)));
    expect(card, isNot('Data no informada'));
    expect(details, isNot('Data no informada'));
  });

  test('A zero date in the create response keeps the chosen time', () async {
    final chosen = DateTime(2027, 1, 15, 18, 30);
    final repository = HttpActivityRepository(
      apiClient: ApiClient(
        client: MockClient(
          (_) async => http.Response.bytes(
            utf8.encode(
              jsonEncode(
                event(
                  start: '0001-01-01T00:00:00Z',
                  end: '0001-01-01T00:00:00Z',
                ),
              ),
            ),
            201,
            headers: {'content-type': 'application/json'},
          ),
        ),
      ),
    );

    final saved = await repository.createActivity(draft(startsAt: chosen));

    expect(saved.startsAt, chosen);
    expect(
      formatActivityWhen(saved, includeDate: true),
      contains(formatActivityTime(chosen)),
    );
    expect(
      formatActivityWhen(saved, includeDate: true),
      isNot(contains('Data no informada')),
    );
  });

  testWidgets('The card renders the local date and time', (tester) async {
    final activity = activityFromJson(
      event(start: '2027-01-15T18:00:00Z', end: '2027-01-15T20:30:00Z'),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ActivityCard(activity: activity, onTap: () {}),
          ),
        ),
      ),
    );

    expect(
      find.text(formatActivityWhen(activity, includeDayMonth: true)),
      findsOneWidget,
    );
    expect(find.textContaining('Data no informada'), findsNothing);
    expect(
      find.textContaining(formatActivityTime(activity.startsAt)),
      findsOneWidget,
    );
  });

  testWidgets('The details screen renders the local start and end time', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final activity = activityFromJson(
      event(start: '2027-01-15T18:00:00Z', end: '2027-01-15T20:30:00Z'),
    );
    final enrollments = FakeEnrollmentRepository()..emit('test-user', {});
    final enrollmentViewModel = EnrollmentViewModel(
      userId: 'test-user',
      repository: enrollments,
    );
    enrollmentViewModel.load();
    addTearDown(() async {
      enrollmentViewModel.dispose();
      await enrollments.dispose();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ActivityDetailsScreen(
          activityId: activity.id,
          repository: FakeActivityRepository()
            ..findActivity = (_) async => activity,
          enrollmentViewModel: enrollmentViewModel,
          clock: () => DateTime(2026, 12, 1),
          openLink: (_) async => true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(formatActivityWhen(activity, includeDate: true)),
      findsOneWidget,
    );
    expect(
      find.text(currentL10n.actUntil(formatActivityEndLabel(activity.endsAt!))),
      findsOneWidget,
    );
    expect(find.textContaining('Data no informada'), findsNothing);
  });

  test('A null start date becomes the unknown-date sentinel', () {
    final json = {...backendEvent(1279), 'start-date': null, 'end-date': null};
    final activity = activityFromJson(json);

    expect(activity.startsAt, unknownEventDate);
    expect(activity.endsAt, isNull);
    expect(
      formatActivityWhen(activity, includeDayMonth: true),
      contains('Data no informada'),
    );
  });

  test('An event without the start-date field is still rejected', () {
    final json = {...backendEvent(1279)}..remove('start-date');

    expect(() => activityFromJson(json), throwsFormatException);
  });
}
