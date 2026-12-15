import 'package:aprop/app/aprop_app.dart';
import 'package:aprop/features/auth/data/demo_auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/activities/fake_enrollment_repository.dart';
import '../features/notifications/fake_notification_repository.dart';
import '../features/notifications/notification_test_data.dart';
import '../features/profile/fake_profile_repositories.dart';

/// Issue #396: screens show what changed elsewhere without restarting.
void main() {
  late FakeNotificationRepository notices;
  late FakeProfileRepository profiles;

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
    profiles = FakeProfileRepository();
    await tester.pumpWidget(
      APropApp(
        authRepository: auth,
        enrollmentRepository: enrollments,
        notificationRepository: notices,
        profileRepository: profiles,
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

  Future<void> resume(WidgetTester tester) async {
    // To the background and back, in the order Android reports it.
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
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

    await resume(tester);

    expect(notices.loads.length, first + 1);
  });

  testWidgets('En tornar a l’app només es torna a llegir la pestanya visible', (
    tester,
  ) async {
    await pumpApp(tester);
    await openTab(tester, 'Avisos');
    await openTab(tester, 'Perfil');
    final notified = notices.loads.length;
    final read = profiles.users.length;

    await resume(tester);
    expect(profiles.users.length, read + 1);

    await openTab(tester, 'Mapa');
    final mapRead = profiles.users.length;
    await resume(tester);
    expect(notices.loads.length, notified);
    expect(profiles.users.length, mapRead);
    expect(tester.takeException(), isNull);
  });
}
