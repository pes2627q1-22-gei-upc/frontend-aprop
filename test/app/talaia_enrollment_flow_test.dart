import 'dart:convert';

import 'package:aprop/app/aprop_app.dart';
import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/activities/data/http_activity_map_repository.dart';
import 'package:aprop/features/activities/data/http_activity_repository.dart';
import 'package:aprop/features/activities/data/http_enrollment_repository.dart';
import 'package:aprop/features/activities/models/geo_bounds.dart';
import 'package:aprop/features/activities/models/geo_point.dart';
import 'package:aprop/features/activities/presentation/screens/activities_screen.dart';
import 'package:aprop/features/auth/data/demo_auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../features/activities/talaia_event_fixture.dart';
import 'app_navigation.dart';

void main() {
  testWidgets(
    '#111: enroll from a Talaia detail and find the same plan in Agenda',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final auth = DemoAuthRepository();
      await auth.signIn(usernameOrEmail: 'laiasoler', password: 'Aprop2026!');
      // Agenda uses the device calendar; keep this fixture on its current day.
      final now = DateTime.now();
      final day = DateTime.utc(now.year, now.month, now.day).toIso8601String();
      final event = {
        ...talaiaEvent(),
        'start-date': day,
        'end-date': day,
        'schedule': null,
      };
      var enrolled = false;
      final writes = <String>[];
      final api = ApiClient(
        baseUrl: Uri.parse('https://api.example.test/'),
        idToken: () async => 'test-token',
        client: MockClient((request) async {
          final path = request.url.path;
          Object body;
          if (request.method == 'POST') {
            expect(path, '/events/401/signup');
            writes.add(path);
            enrolled = true;
            body = {};
          } else if (path == '/events/401/signup') {
            body = {
              'is-enrolled': enrolled,
              'enrolled-count': enrolled ? 1 : 0,
            };
          } else if (path.startsWith('/users/') && path.endsWith('/events')) {
            body = enrolled ? [event] : [];
          } else if (path == '/events/401') {
            body = event;
          } else if (path == '/events' || path == '/events/map') {
            body = [event];
          } else if (path == '/categories') {
            body = [
              {'id': 5, 'name': 'talaia:ambits/astronomic'},
            ];
          } else {
            throw StateError('Unexpected request: ${request.method} $path');
          }
          return http.Response.bytes(
            utf8.encode(jsonEncode(body)),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      final enrollments = HttpEnrollmentRepository(apiClient: api);
      addTearDown(enrollments.dispose);
      await tester.pumpWidget(
        APropApp(
          authRepository: auth,
          activityRepository: HttpActivityRepository(
            apiClient: api,
            clock: () => DateTime(now.year, now.month, now.day),
          ),
          activityMapRepository: HttpActivityMapRepository(
            apiClient: api,
            clock: () => DateTime(now.year, now.month, now.day),
          ),
          enrollmentRepository: enrollments,
          activityClock: () => DateTime(now.year, now.month, now.day),
        ),
      );
      await tester.pumpAndSettle();
      await openMapTab(tester);
      // The test map has no native camera/visible-region callback.
      await tester
          .widget<ActivitiesScreen>(find.byType(ActivitiesScreen))
          .mapViewModel!
          .loadArea(
            const GeoBounds(
              southWest: GeoPoint(latitude: 40, longitude: 0),
              northEast: GeoPoint(latitude: 43, longitude: 4),
            ),
          );
      await tester.pumpAndSettle();
      await tapMarker(tester, '401');
      expect(find.text('Font: Talaia'), findsOneWidget);
      expect(writes, isEmpty);
      await tester.tap(find.text('Eclipsi de Lluna'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Activitat'), findsOneWidget);
      expect(find.text('Extern'), findsOneWidget);
      expect(find.byTooltip('Editar activitat'), findsNothing);
      expect(find.text('Cancel·lar l’activitat'), findsNothing);
      await tester.tap(find.text('M’hi apunto'));
      await tester.pumpAndSettle();
      expect(writes, ['/events/401/signup']);
      await tester.tap(find.widgetWithText(NavigationDestination, 'Agenda'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Font: Talaia'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Eclipsi de Lluna'), findsOneWidget);
      expect(find.text('Extern'), findsOneWidget);
      expect(find.text('Font: Talaia'), findsOneWidget);
      expect(find.text('Apuntat'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
