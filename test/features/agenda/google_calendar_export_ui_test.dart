import 'dart:async';

import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/core/calendar_export/google_calendar_export.dart';
import 'package:aprop/core/calendar_export/google_calendar_export_view_model.dart';
import 'package:aprop/features/agenda/presentation/screens/agenda_screen.dart';
import 'package:aprop/features/profile/models/profile_settings.dart';
import 'package:aprop/features/profile/presentation/screens/profile_settings_screen.dart';
import 'package:aprop/features/profile/presentation/view_models/profile_settings_view_model.dart';
import 'package:aprop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import '../activities/fake_activity_repository.dart';
import '../activities/fake_enrollment_repository.dart';
import '../profile/fake_profile_repositories.dart';
import '../profile/profile_test_data.dart';
import 'agenda_test_data.dart';
import 'fake_google_calendar_export_repository.dart';

GoogleCalendarExportViewModel? sharedExport(
  FakeGoogleCalendarExportRepository? repository,
) {
  if (repository == null) return null;
  final viewModel = GoogleCalendarExportViewModel(repository: repository);
  addTearDown(viewModel.dispose);
  return viewModel;
}

void main() {
  late FakeEnrollmentRepository enrollments;
  late FakeActivityRepository activities;
  late FakeGoogleCalendarExportRepository exporter;
  late FakeProfileSettingsRepository settingsRepository;

  setUp(() {
    LocaleController.active = LocaleController.defaultLocale;
    enrollments = FakeEnrollmentRepository();
    activities = agendaActivityRepository();
    exporter = FakeGoogleCalendarExportRepository();
    settingsRepository = FakeProfileSettingsRepository();
  });

  tearDown(() => enrollments.dispose());

  Future<void> pumpAgenda(
    WidgetTester tester, {
    FakeGoogleCalendarExportRepository? calendarExporter,
    Size size = const Size(390, 844),
    double textScale = 1,
    Locale locale = LocaleController.defaultLocale,
  }) async {
    final previous = LocaleController.active;
    LocaleController.active = locale;
    addTearDown(() => LocaleController.active = previous);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: AgendaScreen(
            userId: agendaUserId,
            enrollmentRepository: enrollments,
            activityRepository: activities,
            googleCalendarExport: sharedExport(calendarExporter),
            onActivitySelected: (_) {},
            now: agendaToday,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpSettings(
    WidgetTester tester, {
    FakeGoogleCalendarExportRepository? calendarExporter,
    Size size = const Size(390, 844),
    double textScale = 1,
    Locale locale = LocaleController.defaultLocale,
  }) async {
    final previous = LocaleController.active;
    LocaleController.active = locale;
    addTearDown(() => LocaleController.active = previous);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: ProfileSettingsScreen(
          user: profileUser,
          repository: settingsRepository,
          googleCalendarExport: sharedExport(calendarExporter),
          onSignOut: () async {},
          onBack: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('AgendaScreen Google Calendar export', () {
    testWidgets('Hides export button when repository is not provided', (
      tester,
    ) async {
      enrollments.emit(agendaUserId, {'jazz'});
      await pumpAgenda(tester, calendarExporter: null);

      expect(
        find.byKey(const ValueKey('agenda-export-google-calendar')),
        findsNothing,
      );
    });

    testWidgets(
      'Shows loading state while exporting and Catalan snackbar with result',
      (tester) async {
        enrollments.emit(agendaUserId, {'jazz'});
        final pending = Completer<GoogleCalendarExportResult?>();
        exporter.onExport = () => pending.future;
        await pumpAgenda(tester, calendarExporter: exporter);

        final button = find.byKey(
          const ValueKey('agenda-export-google-calendar'),
        );
        expect(button, findsOneWidget);
        expect(find.text('Exportar a Google Calendar'), findsOneWidget);

        await tester.tap(button);
        await tester.pump();

        expect(find.text('Exportant a Google Calendar…'), findsOneWidget);
        expect(tester.widget<OutlinedButton>(button).onPressed, isNull);
        expect(exporter.exportCalls, 1);

        pending.complete(
          const GoogleCalendarExportResult(exported: 2, skipped: 1),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('S’han exportat 2 plans a Google Calendar (1 omès).'),
          findsOneWidget,
        );
        expect(tester.widget<OutlinedButton>(button).onPressed, isNotNull);
        expect(find.text('Jazz'), findsOneWidget);
      },
    );

    testWidgets('Shows a non-blocking warning when some plans fail', (
      tester,
    ) async {
      enrollments.emit(agendaUserId, {'jazz'});
      exporter.result = const GoogleCalendarExportResult(
        exported: 2,
        skipped: 1,
        failed: 1,
      );
      await pumpAgenda(tester, calendarExporter: exporter);

      await tester.tap(
        find.byKey(const ValueKey('agenda-export-google-calendar')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'No s’ha pogut exportar 1 pla a Google Calendar. Exportats: 2. Omesos: 1.',
        ),
        findsOneWidget,
      );
      expect(find.text('Jazz'), findsOneWidget);
    });

    testWidgets(
      'Handles cancel, 400, 401 and 502 while keeping Agenda usable',
      (tester) async {
        enrollments.emit(agendaUserId, {'jazz'});
        await pumpAgenda(tester, calendarExporter: exporter);
        final button = find.byKey(
          const ValueKey('agenda-export-google-calendar'),
        );

        // Cancel
        exporter.result = null;
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(
          find.text('S’ha cancel·lat l’exportació a Google Calendar.'),
          findsOneWidget,
        );

        // 400
        exporter.onExport = () async =>
            throw const GoogleCalendarExportException(
              GoogleCalendarExportErrorCode.invalidRequest,
            );
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(
          find.text(
            'El permís de Google Calendar no és vàlid. Torna-ho a provar.',
          ),
          findsOneWidget,
        );

        // 401
        exporter.onExport = () async =>
            throw const GoogleCalendarExportException(
              GoogleCalendarExportErrorCode.unauthorized,
            );
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(
          find.text('Cal tornar a donar permís a Google Calendar.'),
          findsOneWidget,
        );

        // 502 — CA2: non-blocking notice and internal calendar keeps working.
        exporter.onExport = () async =>
            throw const GoogleCalendarExportException(
              GoogleCalendarExportErrorCode.googleUnavailable,
            );
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Google Calendar no està disponible ara mateix. La teva agenda d’AProp! continua funcionant amb normalitat.',
          ),
          findsOneWidget,
        );
        expect(find.text('Setembre de 2026'), findsOneWidget);
        expect(find.text('Jazz'), findsOneWidget);
      },
    );

    testWidgets('No overflow on 320px width with 2x text scale', (
      tester,
    ) async {
      enrollments.emit(agendaUserId, {'jazz'});
      await pumpAgenda(
        tester,
        calendarExporter: exporter,
        size: const Size(320, 640),
        textScale: 2,
      );

      expect(
        find.byKey(const ValueKey('agenda-export-google-calendar')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'Manual export does not enable auto-sync; shows active status once linked and re-auth notice when token expires',
      (tester) async {
        enrollments.emit(agendaUserId, {'jazz'});
        final sharedVm = GoogleCalendarExportViewModel(repository: exporter);
        addTearDown(sharedVm.dispose);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            locale: LocaleController.defaultLocale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: AgendaScreen(
                userId: agendaUserId,
                enrollmentRepository: enrollments,
                activityRepository: activities,
                googleCalendarExport: sharedVm,
                onActivitySelected: (_) {},
                now: agendaToday,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('agenda-google-calendar-auto-sync-status')),
          findsNothing,
        );

        // Manual export must NOT turn auto-sync on implicitly.
        await tester.tap(
          find.byKey(const ValueKey('agenda-export-google-calendar')),
        );
        await tester.pumpAndSettle();

        expect(sharedVm.isAutoSyncEnabled, isFalse);
        expect(
          find.byKey(const ValueKey('agenda-google-calendar-auto-sync-status')),
          findsNothing,
        );

        // Explicitly enabling auto-sync shows the active status indicator.
        await sharedVm.setAutoSyncEnabled(true);
        await tester.pumpAndSettle();

        expect(
          find.text('Sincronització automàtica amb Google Calendar activa'),
          findsOneWidget,
        );

        // Silent auth expires during background sync.
        exporter.syncResult = false;
        await sharedVm.syncEnrolledEvent(
          GoogleCalendarEventData(
            userId: agendaUserId,
            activityId: 'jazz',
            title: 'Jazz',
            startsAt: DateTime(2026, 9, 26),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Torna a autoritzar Google Calendar per continuar sincronitzant automàticament.',
          ),
          findsOneWidget,
        );
      },
    );
  });

  group('ProfileSettingsScreen Google Calendar export', () {
    testWidgets(
      'Asks for confirmation before exporting, then shows progress state and snackbar',
      (tester) async {
        final pending = Completer<GoogleCalendarExportResult?>();
        exporter.onExport = () => pending.future;
        await pumpSettings(tester, calendarExporter: exporter);

        final tile = find.byKey(
          const ValueKey('settings-google-calendar-export'),
        );
        await tester.scrollUntilVisible(tile, 200);
        await tester.pumpAndSettle();

        expect(find.text('Google Calendar'), findsOneWidget);
        expect(find.text('Exportar a Google Calendar'), findsOneWidget);
        expect(find.text('No connectat'), findsNothing);

        await tester.tap(tile);
        await tester.pumpAndSettle();

        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.text('Vols exportar a Google Calendar?'), findsOneWidget);
        expect(
          find.text(
            'S’exportaran els plans pendents de la teva agenda al teu Google Calendar. Si encara no has donat permís, Google te’l demanarà.',
          ),
          findsOneWidget,
        );
        expect(exporter.exportCalls, 0);

        await tester.tap(
          find.byKey(const ValueKey('settings-google-calendar-export-confirm')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(AlertDialog), findsNothing);
        expect(exporter.exportCalls, 1);
        expect(find.text('Exportant a Google Calendar…'), findsOneWidget);
        expect(tester.widget<ListTile>(tile).onTap, isNull);

        pending.complete(
          const GoogleCalendarExportResult(exported: 1, skipped: 0),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('S’ha exportat 1 pla a Google Calendar.'),
          findsOneWidget,
        );
        expect(tester.widget<ListTile>(tile).onTap, isNotNull);
      },
    );

    testWidgets(
      'Cancelling or dismissing confirmation dialog does not export',
      (tester) async {
        await pumpSettings(tester, calendarExporter: exporter);

        final tile = find.byKey(
          const ValueKey('settings-google-calendar-export'),
        );
        await tester.scrollUntilVisible(tile, 200);
        await tester.pumpAndSettle();

        // Cancel via button.
        await tester.tap(tile);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey('settings-google-calendar-export-cancel')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AlertDialog), findsNothing);
        expect(exporter.exportCalls, 0);
        expect(find.byType(SnackBar), findsNothing);
        expect(tester.widget<ListTile>(tile).onTap, isNotNull);

        // Dismiss by tapping outside the dialog.
        await tester.tap(tile);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(find.byType(AlertDialog), findsNothing);
        expect(exporter.exportCalls, 0);
        expect(find.byType(SnackBar), findsNothing);
      },
    );

    testWidgets('Shows localized confirmation dialog in Spanish and English', (
      tester,
    ) async {
      await pumpSettings(
        tester,
        calendarExporter: exporter,
        locale: const Locale('es'),
      );

      final tile = find.byKey(
        const ValueKey('settings-google-calendar-export'),
      );
      await tester.scrollUntilVisible(tile, 200);
      await tester.pumpAndSettle();

      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.text('¿Quieres exportar a Google Calendar?'), findsOneWidget);
      expect(find.text('Cancelar'), findsOneWidget);
      expect(find.text('Exportar'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('settings-google-calendar-export-cancel')),
      );
      await tester.pumpAndSettle();

      await pumpSettings(
        tester,
        calendarExporter: exporter,
        locale: const Locale('en'),
      );
      await tester.scrollUntilVisible(tile, 200);
      await tester.pumpAndSettle();

      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.text('Export to Google Calendar?'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Export'), findsOneWidget);
      expect(exporter.exportCalls, 0);
    });

    testWidgets('Shows non-blocking snackbar on 502 error in Settings', (
      tester,
    ) async {
      exporter.onExport = () async => throw const GoogleCalendarExportException(
        GoogleCalendarExportErrorCode.googleUnavailable,
      );
      await pumpSettings(tester, calendarExporter: exporter);

      final tile = find.byKey(
        const ValueKey('settings-google-calendar-export'),
      );
      await tester.scrollUntilVisible(tile, 200);
      await tester.pumpAndSettle();

      await tester.tap(tile);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('settings-google-calendar-export-confirm')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Google Calendar no està disponible ara mateix. La teva agenda d’AProp! continua funcionant amb normalitat.',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('No overflow on 320px width with 2x text scale', (
      tester,
    ) async {
      await pumpSettings(
        tester,
        calendarExporter: exporter,
        size: const Size(320, 640),
        textScale: 2,
      );

      final tile = find.byKey(
        const ValueKey('settings-google-calendar-export'),
      );
      await tester.scrollUntilVisible(tile, 200);
      await tester.pumpAndSettle();

      expect(tile, findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(tile);
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(
        find.byKey(const ValueKey('settings-google-calendar-export-confirm')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'Toggles automatic Google Calendar sync switch on and off in Settings',
      (tester) async {
        await pumpSettings(tester, calendarExporter: exporter);

        final autoSyncSwitch = find.byKey(
          const ValueKey('settings-google-calendar-auto-sync'),
        );
        await tester.scrollUntilVisible(autoSyncSwitch, 200);
        await tester.pumpAndSettle();

        expect(find.text('Sincronització automàtica'), findsOneWidget);
        expect(find.text('Desactivada'), findsOneWidget);
        expect(tester.widget<SwitchListTile>(autoSyncSwitch).value, isFalse);

        // Cancelled consent keeps switch off.
        exporter.result = null;
        await tester.tap(autoSyncSwitch);
        await tester.pumpAndSettle();
        expect(tester.widget<SwitchListTile>(autoSyncSwitch).value, isFalse);

        // Confirmed consent turns switch on and exports plans.
        exporter.result = const GoogleCalendarExportResult(
          exported: 1,
          skipped: 0,
        );
        await tester.tap(autoSyncSwitch);
        await tester.pumpAndSettle();
        expect(tester.widget<SwitchListTile>(autoSyncSwitch).value, isTrue);
        expect(find.text('Activa'), findsOneWidget);

        // Turning off disables auto-sync.
        await tester.tap(autoSyncSwitch);
        await tester.pumpAndSettle();
        expect(tester.widget<SwitchListTile>(autoSyncSwitch).value, isFalse);
        expect(
          find.text(
            'S’ha desactivat la sincronització automàtica amb Google Calendar.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Allows re-authorizing auto-sync directly from Settings when silent auth expires',
      (tester) async {
        final sharedVm = GoogleCalendarExportViewModel(repository: exporter);
        addTearDown(sharedVm.dispose);
        await sharedVm.setAutoSyncEnabled(true);
        exporter.syncResult = false;
        await sharedVm.syncEnrolledEvent(
          GoogleCalendarEventData(
            userId: agendaUserId,
            activityId: 'jazz',
            title: 'Jazz',
            startsAt: DateTime(2026, 9, 26),
          ),
        );
        expect(sharedVm.isAutoSyncEnabled, isTrue);
        expect(sharedVm.needsReauthorization, isTrue);

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            locale: LocaleController.defaultLocale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: ProfileSettingsScreen(
              user: profileUser,
              repository: settingsRepository,
              googleCalendarExport: sharedVm,
              onSignOut: () async {},
              onBack: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        final reauthButton = find.byKey(
          const ValueKey('settings-google-calendar-reauthorize'),
        );
        await tester.scrollUntilVisible(reauthButton, 200);
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Torna a autoritzar Google Calendar per continuar sincronitzant automàticament.',
          ),
          findsOneWidget,
        );
        expect(find.text('Tornar a autoritzar'), findsOneWidget);
        expect(
          tester
              .widget<SwitchListTile>(
                find.byKey(
                  const ValueKey('settings-google-calendar-auto-sync'),
                ),
              )
              .value,
          isTrue,
        );

        final callsBefore = exporter.exportCalls;
        exporter.result = const GoogleCalendarExportResult(
          exported: 1,
          skipped: 0,
        );
        await tester.tap(reauthButton);
        await tester.pumpAndSettle();

        expect(exporter.exportCalls, callsBefore + 1);
        expect(sharedVm.isAutoSyncEnabled, isTrue);
        expect(sharedVm.needsReauthorization, isFalse);
        expect(reauthButton, findsNothing);
        expect(find.text('Activa'), findsOneWidget);
        expect(
          find.text('S’ha exportat 1 pla a Google Calendar.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Uses On/Off labels for automatic sync status in English locale',
      (tester) async {
        await pumpSettings(
          tester,
          calendarExporter: exporter,
          locale: const Locale('en'),
        );

        final autoSyncSwitch = find.byKey(
          const ValueKey('settings-google-calendar-auto-sync'),
        );
        await tester.scrollUntilVisible(autoSyncSwitch, 200);
        await tester.pumpAndSettle();

        expect(find.text('Off'), findsOneWidget);

        await tester.tap(autoSyncSwitch);
        await tester.pumpAndSettle();

        expect(find.text('On'), findsOneWidget);
        expect(find.text('Active'), findsNothing);
      },
    );
  });

  group('ProfileSettingsViewModel Google Calendar export', () {
    test(
      'Blocks overlapping actions while exporting and handles cancel/errors',
      () async {
        var signOuts = 0;
        final viewModel = ProfileSettingsViewModel(
          userId: 'user-a',
          repository: settingsRepository,
          googleCalendarExport: sharedExport(exporter),
          onSignOut: () async => signOuts++,
        );
        addTearDown(viewModel.dispose);
        await viewModel.load();

        final pending = Completer<GoogleCalendarExportResult?>();
        exporter.onExport = () => pending.future;

        final first = viewModel.exportToGoogleCalendar();
        expect(viewModel.isExportingGoogleCalendar, isTrue);
        expect(viewModel.isBusy, isTrue);

        // Concurrent actions are ignored while export is in flight.
        final second = await viewModel.exportToGoogleCalendar();
        await viewModel.signOut();
        await viewModel.updatePreference(ProfilePreference.showMyPlans, true);
        expect(second, isA<GoogleCalendarExportIgnored>());
        expect(signOuts, 0);
        expect(settingsRepository.updates, isEmpty);

        pending.complete(null);
        final cancelled = await first;
        expect(cancelled, isA<GoogleCalendarExportCancelled>());
        expect(viewModel.isExportingGoogleCalendar, isFalse);
        expect(viewModel.isBusy, isFalse);

        // Error handling
        exporter.onExport = () async =>
            throw const GoogleCalendarExportException(
              GoogleCalendarExportErrorCode.unauthorized,
            );
        final failed = await viewModel.exportToGoogleCalendar();
        expect(
          failed,
          isA<GoogleCalendarExportFailure>().having(
            (f) => f.code,
            'code',
            GoogleCalendarExportErrorCode.unauthorized,
          ),
        );
        expect(viewModel.isExportingGoogleCalendar, isFalse);
      },
    );
  });
}
