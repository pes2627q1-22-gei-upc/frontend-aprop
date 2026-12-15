import 'package:aprop/app/aprop_app.dart';
import 'package:aprop/features/auth/data/demo_auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/activities/fake_enrollment_repository.dart';
import '../features/notifications/fake_notification_repository.dart';
import '../features/notifications/notification_test_data.dart';

/// Issue #396: screens show what changed elsewhere without restarting.
void main() {
  late FakeNotificationRepository notices;

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final auth = DemoAuthRepository();
    await auth.signIn(usernameOrEmail: 'laiasoler', password: 'Aprop2026!');
    final enrollments = FakeEnrollmentRepository();
    addTearDown(enrollments.dispose);
    notices = FakeNotificationRepository(
      inboxes: {
        'demo-laiasoler': [eventNotice()],
      },
    );
    await tester.pumpWidget(
      APropApp(
        authRepository: auth,
        enrollmentRepository: enrollments,
        notificationRepository: notices,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openTab(WidgetTester tester, String name) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(name),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Avisos es torna a llegir cada cop que s’hi entra', (
    tester,
  ) async {
    await pumpApp(tester);
    await openTab(tester, 'Avisos');
    final first = notices.loads.length;

    await openTab(tester, 'Perfil');
    await openTab(tester, 'Avisos');

    expect(notices.loads.length, first + 1);
  });

  testWidgets('En tornar a l’app es torna a llegir la pestanya visible', (
    tester,
  ) async {
    await pumpApp(tester);
    await openTab(tester, 'Avisos');
    final first = notices.loads.length;

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(notices.loads.length, first + 1);
  });
}
