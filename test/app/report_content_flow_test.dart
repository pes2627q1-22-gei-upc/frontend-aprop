import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/reports/data/http_report_repository.dart';
import 'package:aprop/features/activities/models/discovery_feed.dart';

import '../features/activities/fake_discovery_repository.dart';

import 'package:aprop/app/aprop_app.dart';
import 'package:aprop/features/activities/models/activity.dart';
import 'package:aprop/features/auth/data/demo_auth_repository.dart';
import 'package:aprop/features/profile/models/public_profile.dart';
import 'package:aprop/features/profile/models/user_profile.dart';
import 'package:aprop/features/profile/repositories/public_profile_repository.dart';
import 'package:aprop/features/reports/presentation/screens/report_screen.dart';
import 'package:aprop/features/reports/repositories/report_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/activities/fake_activity_repository.dart';
import '../features/activities/fake_enrollment_repository.dart';
import '../features/reports/report_test_data.dart';

class _Profiles implements PublicProfileRepository {
  @override
  Future<PublicProfile> getPublicProfile(String id) async => PublicProfile(
    profile: UserProfile(
      userId: id,
      displayName: 'Laia Soler',
      username: 'laiasoler',
      progress: const ProfileProgress(level: null, experience: 0),
    ),
    plansVisible: false,
    isFriend: false,
  );
  @override
  Future<List<Activity>> getCreatedActivities(String id) async => [];
  @override
  Future<List<Activity>> getPastPlans(String id) async => [];
  @override
  Future<FriendRequestResult> sendFriendRequest(String id) async =>
      FriendRequestResult.sent;
}

void main() {
  late FakeActivityRepository activities;
  late FakeEnrollmentRepository enrollments;
  late FakeReportRepository reports;
  late DemoAuthRepository auth;
  final writes = <http.Request>[];
  Future<void> pump(
    WidgetTester tester, {
    bool reporting = true,
    Activity? event,
    bool live = false,
  }) async {
    final activity = event ?? reportActivity();
    writes.clear();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    activities = FakeActivityRepository()
      ..activities = [activity]
      ..findActivity = (_) async => activity;
    enrollments = FakeEnrollmentRepository();
    addTearDown(enrollments.dispose);
    reports = FakeReportRepository();
    auth = DemoAuthRepository();
    await auth.signIn(usernameOrEmail: 'laiasoler', password: 'Aprop2026!');
    final client = ApiClient(
      idToken: () async => 'report-token',
      client: MockClient((request) async {
        if (request.method == 'GET') {
          return http.Response(
            jsonEncode({'id': reporterId, 'firebase-uid': 'demo-laiasoler'}),
            200,
          );
        }
        writes.add(request);
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'id': 42,
              'type': 'Event',
              'state': 'Pending',
              'reason': body['reason'],
              'ex-officio': false,
              'reported-event': {'id': 12},
            }),
          ),
          201,
        );
      }),
    );
    addTearDown(client.close);
    await tester.pumpWidget(
      APropApp(
        authRepository: auth,
        activityRepository: activities,
        enrollmentRepository: enrollments,
        discoveryRepository: FakeDiscoveryRepository()
          ..feed = DiscoveryFeed(recommended: [], featured: [activity]),
        publicProfileRepository: _Profiles(),
        reportRepository: reporting
            ? (live ? HttpReportRepository(apiClient: client) : reports)
            : null,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Teatre sota les estrelles').first);
    await tester.pumpAndSettle();
  }

  Future<void> report(WidgetTester tester, String text) async {
    await tester.tap(find.byTooltip('Més opcions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
    expect(find.byType(ReportScreen), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('report-reason')),
      'Motiu',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('report-submit')));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Activity → report → confirmed receipt returns to same detail without enrollment or withdrawal',
    (tester) async {
      await pump(tester);
      await report(tester, 'Denunciar activitat');
      expect(reports.submissions.single.target.id, '12');
      expect(find.text('Denúncia enviada per revisar.'), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'Activitat'), findsOneWidget);
      expect(enrollments.enrolledRequests, isEmpty);
      expect(find.text('Retirada'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Creator profile → report → back preserves profile and underlying detail',
    (tester) async {
      await pump(tester);
      final creator = find.byKey(const ValueKey('activity-creator-profile'));
      await tester.scrollUntilVisible(
        creator,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(creator);
      await tester.pumpAndSettle();
      await report(tester, 'Denunciar usuari');
      expect(reports.submissions.single.target.id, reportedId);
      expect(find.widgetWithText(AppBar, 'laiasoler'), findsOneWidget);
      await tester.tap(find.byTooltip('Tornar enrere'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Activitat'), findsOneWidget);
      expect(enrollments.enrolledRequests, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('No reporting service means no simulated report action', (
    tester,
  ) async {
    await pump(tester, reporting: false);
    expect(find.byKey(const ValueKey('activity-report-options')), findsNothing);
  });
  testWidgets(
    'Duplicate report retains draft and leaves the activity unchanged',
    (tester) async {
      await pump(tester);
      reports.error = const ReportFailure(ReportFailureKind.alreadyPending);
      await report(tester, 'Denunciar activitat');
      expect(find.byType(ReportScreen), findsOneWidget);
      expect(find.textContaining('Ja tens una denúncia'), findsOneWidget);
      expect(enrollments.enrolledRequests, isEmpty);
    },
  );
  testWidgets('Signing out while form is open removes its private draft', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Més opcions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Denunciar activitat'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('report-reason')),
      'Private reason',
    );
    await auth.signOut();
    await tester.pumpAndSettle();
    expect(find.byType(ReportScreen), findsNothing);
    expect(find.text('Private reason'), findsNothing);
    expect(reports.submissions, isEmpty);
  });
  testWidgets(
    'Composed HTTP flow sends authenticated real contract and does not enroll',
    (tester) async {
      await pump(tester, live: true);
      await report(tester, 'Denunciar activitat');
      expect(writes.length, 1);
      expect(writes.single.url.path, '/reports/events');
      expect(writes.single.headers['Authorization'], 'Bearer report-token');
      expect(jsonDecode(writes.single.body), {
        'event-id': 12,
        'reason': 'Motiu',
      });
      expect(find.text('Denúncia enviada per revisar.'), findsOneWidget);
      expect(enrollments.enrolledRequests, isEmpty);
    },
  );
  for (final entry in {
    'official': reportActivity(source: ActivitySource.culturalAgenda),
    'external': reportActivity(source: ActivitySource.external),
    'own': reportActivity(creatorId: 'demo-laiasoler'),
    'withdrawn': reportActivity(state: ActivityState.withdrawn),
    'missing author': reportActivity(creatorId: null),
  }.entries) {
    testWidgets('${entry.key} detail has no report action', (tester) async {
      await pump(tester, event: entry.value);
      expect(
        find.byKey(const ValueKey('activity-report-options')),
        findsNothing,
      );
      expect(reports.submissions, isEmpty);
    });
  }
  testWidgets('Cancelled unofficial event remains reportable', (tester) async {
    await pump(tester, event: reportActivity(state: ActivityState.cancelled));
    expect(
      find.byKey(const ValueKey('activity-report-options')),
      findsOneWidget,
    );
    await report(tester, 'Denunciar activitat');
    expect(reports.submissions.length, 1);
  });
}
