import 'dart:convert';

import 'package:aprop/app/aprop_app.dart';
import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/auth/data/demo_auth_repository.dart';
import 'package:aprop/features/profile/data/http_xp_history_repository.dart';
import 'package:aprop/features/profile/presentation/screens/profile_screen.dart';
import 'package:aprop/features/profile/presentation/screens/xp_history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../features/activities/fake_enrollment_repository.dart';
import '../features/profile/backend_profile_fixture.dart';

void main() {
  testWidgets(
    'Profile opens authenticated XP history and preserves the profile and tab histories',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final auth = DemoAuthRepository();
      await auth.signIn(usernameOrEmail: 'laiasoler', password: 'Aprop2026!');
      final account = (await tester.runAsync(
        () => auth.authStateChanges().first,
      ))!;
      var historyCalls = 0;
      final requests = <http.Request>[];
      final client = ApiClient(
        idToken: () async => 'history-token',
        client: MockClient((request) async {
          requests.add(request);
          expect(request.method, 'GET');
          expect(request.headers['Authorization'], 'Bearer history-token');
          if (request.url.path == '/users/me') {
            return http.Response(
              jsonEncode(backendProfile(account: account.id)),
              200,
            );
          }
          expect(request.url.path, '/users/me/xp-history');
          expect(request.url.queryParameters, {
            'pageNum': '0',
            'pageSize': '20',
          });
          historyCalls++;
          return http.Response(
            jsonEncode({
              'items': [
                {
                  'action': 'interest-test',
                  'points': 10,
                  'earned-at': '2026-12-05T00:00:00Z',
                },
              ],
              'total': 1,
              'page-num': 0,
              'page-size': 20,
            }),
            200,
          );
        }),
      );
      addTearDown(client.close);
      final enrollments = FakeEnrollmentRepository();
      addTearDown(enrollments.dispose);
      await tester.pumpWidget(
        APropApp(
          authRepository: auth,
          enrollmentRepository: enrollments,
          xpHistoryRepository: HttpXpHistoryRepository(apiClient: client),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(NavigationDestination, 'Perfil'));
      await tester.pumpAndSettle();
      final created = find.widgetWithText(Tab, 'Creats per mi');
      await tester.scrollUntilVisible(
        created,
        160,
        scrollable: find
            .descendant(
              of: find.byType(ProfileScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(created);
      await tester.pumpAndSettle();
      final history = find.byKey(const ValueKey('profile-xp-history'));
      await tester.ensureVisible(history);
      await tester.tap(history);
      await tester.pumpAndSettle();
      expect(find.byType(XpHistoryScreen), findsOneWidget);
      expect(find.text('+10 XP'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(historyCalls, 1);

      await tester.tap(find.widgetWithText(NavigationDestination, 'Inici'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(NavigationDestination, 'Perfil'));
      await tester.pumpAndSettle();
      expect(find.byType(XpHistoryScreen), findsOneWidget);
      expect(historyCalls, 1);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.byType(XpHistoryScreen), findsNothing);
      final tabBar = find.byType(TabBar);
      expect(DefaultTabController.of(tester.element(tabBar)).index, 1);
      expect(requests, hasLength(2));
      expect(tester.takeException(), isNull);
    },
  );
}
