import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/features/notifications/models/app_notification.dart';
import 'package:aprop/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:aprop/features/profile/models/user_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_notification_repository.dart';
import 'notification_test_data.dart';

void main() {
  late FakeNotificationRepository repository;
  late int profileOpenings;

  setUp(() {
    repository = FakeNotificationRepository(
      inboxes: {
        'user-a': [
          AppNotification.levelUp(
            id: 'level-up',
            receivedAt: DateTime(2026, 9, 27, 18),
            level: ProfileLevel.explorer,
          ),
        ],
      },
    );
    profileOpenings = 0;
  });

  Future<void> pumpScreen(WidgetTester tester, {bool canOpenProfile = true}) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: NotificationsScreen(
            userId: 'user-a',
            repository: repository,
            onActivitySelected: (_) {},
            onOwnProfileSelected: canOpenProfile
                ? () => profileOpenings++
                : null,
            now: () => notificationNow,
          ),
        ),
      ),
    );
  }

  test('A level-up notice has no filter of its own', () {
    expect(NotificationType.levelUp.category, isNull);
  });

  testWidgets('says the new level and only appears under All', (tester) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    expect(find.text('Has pujat de nivell! Ara ets Explorador/a.'), findsOne);

    for (final filter in ['social', 'reminders', 'recommendations']) {
      await tester.tap(find.byKey(ValueKey('notification-filter-$filter')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Has pujat de nivell'), findsNothing);
    }
  });

  testWidgets('«Veure perfil» marks it as read and opens the own profile', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('notification-own-profile-level-up')),
    );
    await tester.pumpAndSettle();

    expect(repository.reads, ['user-a/level-up']);
    expect(profileOpenings, 1);
  });

  testWidgets('without a profile to open there is no button', (tester) async {
    await pumpScreen(tester, canOpenProfile: false);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('notification-own-profile-level-up')),
      findsNothing,
    );
  });

  testWidgets('without a known level it shows the backend text', (
    tester,
  ) async {
    repository = FakeNotificationRepository(
      inboxes: {
        'user-a': [
          AppNotification.received(
            id: 'level-up',
            type: NotificationType.levelUp,
            receivedAt: DateTime(2026, 9, 27, 18),
            isRead: false,
            text: 'Has assolit el nivell "Mestre/a". Enhorabona!',
          ),
        ],
      },
    );
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    expect(
      find.text('Has assolit el nivell "Mestre/a". Enhorabona!'),
      findsOne,
    );
    expect(
      find.byKey(const ValueKey('notification-own-profile-level-up')),
      findsOne,
    );
  });
}
