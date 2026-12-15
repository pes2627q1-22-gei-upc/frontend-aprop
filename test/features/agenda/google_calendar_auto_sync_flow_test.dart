import 'package:aprop/app/aprop_app.dart';
import 'package:aprop/core/calendar_export/shared_preferences_google_calendar_link_storage.dart';
import 'package:aprop/features/activities/presentation/view_models/enrollment_view_model.dart';
import 'package:aprop/features/auth/data/demo_auth_repository.dart';
import 'package:aprop/features/auth/models/app_user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/app_navigation.dart';
import '../activities/fake_enrollment_repository.dart';
import '../auth/session_auth_fake.dart';
import 'fake_google_calendar_export_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('EnrollmentViewModel sync hooks', () {
    test('Fires onEnrolled and onUnenrolled only after repository confirmation and ignores undo', () async {
      final repository = FakeEnrollmentRepository()..emit('user-1', {});
      addTearDown(repository.dispose);
      final enrolled = <String>[];
      final unenrolled = <String>[];
      final viewModel = EnrollmentViewModel(
        userId: 'user-1',
        repository: repository,
        onEnrolled: (id) async => enrolled.add(id),
        onUnenrolled: (id) async => unenrolled.add(id),
      );
      addTearDown(viewModel.dispose);
      await viewModel.load();
      await Future<void>.delayed(Duration.zero);

      await viewModel.enroll('act-1');
      expect(enrolled, ['act-1']);
      expect(unenrolled, isEmpty);

      // Deferred unenroll cancelled by undo must NOT call onUnenrolled or onEnrolled.
      viewModel.unenrollLater('act-1', delay: const Duration(milliseconds: 50));
      viewModel.undoUnenroll('act-1');
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(enrolled, ['act-1']);
      expect(unenrolled, isEmpty);

      // Confirmed deferred unenroll fires onUnenrolled.
      viewModel.unenrollLater('act-1', delay: const Duration(milliseconds: 20));
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(unenrolled, ['act-1']);
    });

    test(
      'Swallows callback failures without breaking enrollment or unenrollment',
      () async {
        final repository = FakeEnrollmentRepository()..emit('user-1', {});
        addTearDown(repository.dispose);
        final viewModel = EnrollmentViewModel(
          userId: 'user-1',
          repository: repository,
          onEnrolled: (_) async => throw StateError('calendar down'),
          onUnenrolled: (_) async => throw StateError('calendar down'),
        );
        addTearDown(viewModel.dispose);
        await viewModel.load();
        await Future<void>.delayed(Duration.zero);

        await viewModel.enroll('act-1');
        expect(viewModel.isEnrolled('act-1'), isTrue);
        expect(viewModel.errorFor('act-1'), isNull);

        await viewModel.unenroll('act-1');
        expect(viewModel.isEnrolled('act-1'), isFalse);
        expect(viewModel.errorFor('act-1'), isNull);
      },
    );

    test(
      'Flushes pending deferred unenroll and calls onUnenrolled on dispose',
      () async {
        final repository = FakeEnrollmentRepository()
          ..emit('user-1', {'act-1'});
        addTearDown(repository.dispose);
        final unenrolled = <String>[];
        final viewModel = EnrollmentViewModel(
          userId: 'user-1',
          repository: repository,
          onUnenrolled: (id) async => unenrolled.add(id),
        );
        await viewModel.load();
        await Future<void>.delayed(Duration.zero);

        viewModel.unenrollLater('act-1', delay: const Duration(seconds: 5));
        expect(unenrolled, isEmpty);

        viewModel.dispose();
        await Future<void>.delayed(Duration.zero);
        expect(repository.unenrolledRequests, ['user-1/act-1']);
        expect(unenrolled, ['act-1']);
      },
    );

    test(
      'Does not call onUnenrolled on dispose when flushed unenroll fails',
      () async {
        final repository = FakeEnrollmentRepository()
          ..emit('user-1', {'act-1'})
          ..onUnenroll = (_, _) async => throw StateError('offline');
        addTearDown(repository.dispose);
        final unenrolled = <String>[];
        final viewModel = EnrollmentViewModel(
          userId: 'user-1',
          repository: repository,
          onUnenrolled: (id) async => unenrolled.add(id),
        );
        await viewModel.load();
        await Future<void>.delayed(Duration.zero);

        viewModel.unenrollLater('act-1', delay: const Duration(seconds: 5));
        viewModel.dispose();
        await Future<void>.delayed(Duration.zero);
        expect(repository.unenrolledRequests, ['user-1/act-1']);
        expect(unenrolled, isEmpty);
      },
    );
  });

  group('SharedPreferencesGoogleCalendarLinkStorage', () {
    test('Isolates linked state per user account', () async {
      const storage = SharedPreferencesGoogleCalendarLinkStorage();

      expect(await storage.loadAutoSyncEnabled('user-a'), isNull);
      expect(await storage.loadAutoSyncEnabled('user-b'), isNull);

      await storage.saveAutoSyncEnabled('user-a', true);
      expect(await storage.loadAutoSyncEnabled('user-a'), isTrue);
      expect(await storage.loadAutoSyncEnabled('user-b'), isNull);

      await storage.saveAutoSyncEnabled('user-a', false);
      expect(await storage.loadAutoSyncEnabled('user-a'), isFalse);
      expect(await storage.loadAutoSyncEnabled('user-b'), isNull);
    });
  });

  group('MainShell end-to-end Google Calendar auto-sync', () {
    Future<void> enableAutoSyncInSettings(WidgetTester tester) async {
      await tester.tap(find.widgetWithText(NavigationDestination, 'Perfil'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      final autoSyncSwitch = find.byKey(
        const ValueKey('settings-google-calendar-auto-sync'),
      );
      await tester.scrollUntilVisible(
        autoSyncSwitch,
        200,
        scrollable: find.descendant(
          of: find.byKey(const PageStorageKey('profile-settings-scroll')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(autoSyncSwitch);
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(autoSyncSwitch).value, isTrue);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      // Let any Settings export SnackBar dismiss before interacting with cards.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'Links explicitly via Settings, syncs with backend UUID, keeps event on Desfer undo, and deletes after window',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        const backendUuid = '550e8400-e29b-41d4-a716-446655440000';
        final auth = SessionAuthFake(
          user: const AppUser(
            id: 'firebase-uid-must-not-be-hashed',
            serverId: backendUuid,
            email: 'laia@aprop.cat',
            firstName: 'Laia',
            lastName: 'Soler',
            emailVerified: true,
            username: 'laiasoler',
          ),
        );
        final calendarRepo = FakeGoogleCalendarExportRepository();

        await tester.pumpWidget(
          APropApp(
            authRepository: auth,
            googleCalendarExportRepository: calendarRepo,
          ),
        );
        await tester.pumpAndSettle();

        // 1. Before linking Google Calendar, manual export does NOT enable auto-sync.
        await tester.tap(find.widgetWithText(NavigationDestination, 'Agenda'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('agenda-export-google-calendar')),
        );
        await tester.pumpAndSettle();
        expect(calendarRepo.exportCalls, 1);
        expect(
          find.byKey(const ValueKey('agenda-google-calendar-auto-sync-status')),
          findsNothing,
        );
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        // Enrolling after manual export alone must NOT auto-sync.
        await openMapTab(tester);
        await tapMarker(tester, 'demo-theatre');
        final theatreCard = find.byKey(const ValueKey('demo-theatre'));
        await tester.tap(
          find.descendant(of: theatreCard, matching: find.text('M’hi apunto')),
        );
        await tester.pumpAndSettle();
        expect(calendarRepo.syncedEvents, isEmpty);

        // 2. Explicitly enable automatic sync in Configuració.
        await enableAutoSyncInSettings(tester);
        expect(calendarRepo.exportCalls, 2);

        // Agenda now shows the active auto-sync indicator.
        await tester.tap(find.widgetWithText(NavigationDestination, 'Agenda'));
        await tester.pumpAndSettle();
        expect(
          find.text('Sincronització automàtica amb Google Calendar activa'),
          findsOneWidget,
        );

        // 3. Enrol in another activity -> synced with backend UUID (not Firebase UID).
        await openMapTab(tester);
        await tapMarker(tester, 'demo-jazz');
        final jazzCard = find.byKey(const ValueKey('demo-jazz'));
        await tester.tap(
          find.descendant(of: jazzCard, matching: find.text('M’hi apunto')),
        );
        await tester.pumpAndSettle();

        expect(calendarRepo.syncedEvents, hasLength(1));
        expect(calendarRepo.syncedEvents.single.userId, backendUuid);
        expect(calendarRepo.syncedEvents.single.activityId, 'demo-jazz');
        expect(calendarRepo.syncedEvents.single.title, 'Jazz al parc');

        // 4. Unenrol, settle the SnackBar, and press "Desfer" -> stays enrolled & does NOT delete.
        await tester.tap(
          find.descendant(of: jazzCard, matching: find.text('Desapunta’m')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Desfer'), findsOneWidget);
        await tester.tap(find.text('Desfer'));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 6));
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: jazzCard, matching: find.text('Desapunta’m')),
          findsOneWidget,
        );
        expect(calendarRepo.removedEvents, isEmpty);

        // 5. Unenrol and let the 5s undo window expire -> deletes from Calendar with backend UUID!
        await tester.tap(
          find.descendant(of: jazzCard, matching: find.text('Desapunta’m')),
        );
        await tester.pump(const Duration(seconds: 6));
        await tester.pumpAndSettle();
        expect(calendarRepo.removedEvents, hasLength(1));
        expect(calendarRepo.removedEvents.single.userId, backendUuid);
        expect(calendarRepo.removedEvents.single.activityId, 'demo-jazz');
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Skips automatic sync when backend serverId is unknown instead of hashing Firebase UID',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final auth = DemoAuthRepository();
        await auth.signIn(usernameOrEmail: 'laiasoler', password: 'Aprop2026!');
        final calendarRepo = FakeGoogleCalendarExportRepository();

        await tester.pumpWidget(
          APropApp(
            authRepository: auth,
            googleCalendarExportRepository: calendarRepo,
          ),
        );
        await tester.pumpAndSettle();

        await enableAutoSyncInSettings(tester);

        await openMapTab(tester);
        await tapMarker(tester, 'demo-jazz');
        final jazzCard = find.byKey(const ValueKey('demo-jazz'));
        await tester.tap(
          find.descendant(of: jazzCard, matching: find.text('M’hi apunto')),
        );
        await tester.pumpAndSettle();
        expect(calendarRepo.syncedEvents, isEmpty);

        await tester.tap(
          find.descendant(of: jazzCard, matching: find.text('Desapunta’m')),
        );
        await tester.pump(const Duration(seconds: 6));
        await tester.pumpAndSettle();
        expect(calendarRepo.removedEvents, isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
