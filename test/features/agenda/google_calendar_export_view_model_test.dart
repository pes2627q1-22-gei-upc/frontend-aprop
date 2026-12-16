import 'dart:async';

import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/core/calendar_export/google_calendar_export.dart';
import 'package:aprop/core/calendar_export/google_calendar_export_view_model.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';

import 'fake_google_calendar_export_repository.dart';

String? _message(GoogleCalendarExportOutcome outcome) =>
    GoogleCalendarExportViewModel.formatMessage(currentL10n, outcome);

void main() {
  late FakeGoogleCalendarExportRepository repository;
  late GoogleCalendarExportViewModel viewModel;

  setUp(() {
    LocaleController.active = LocaleController.defaultLocale;
    repository = FakeGoogleCalendarExportRepository();
    viewModel = GoogleCalendarExportViewModel(repository: repository);
  });

  tearDown(() => viewModel.dispose());

  test(
    'Exports plans and formats Catalan messages for all result combinations',
    () async {
      repository.result = const GoogleCalendarExportResult(
        exported: 3,
        skipped: 0,
      );
      final multi = await viewModel.exportToGoogleCalendar();
      expect(
        multi,
        isA<GoogleCalendarExportSuccess>().having(
          (s) => s.result,
          'result',
          const GoogleCalendarExportResult(exported: 3, skipped: 0),
        ),
      );
      expect(_message(multi), 'S’han exportat 3 plans a Google Calendar.');
      expect(viewModel.isExporting, isFalse);

      repository.result = const GoogleCalendarExportResult(
        exported: 1,
        skipped: 2,
      );
      final mixed = await viewModel.exportToGoogleCalendar();
      expect(
        _message(mixed),
        'S’ha exportat 1 pla a Google Calendar (2 omesos).',
      );

      repository.result = const GoogleCalendarExportResult(
        exported: 0,
        skipped: 1,
      );
      final allSkipped = await viewModel.exportToGoogleCalendar();
      expect(
        _message(allSkipped),
        'El pla ja s’havia exportat a Google Calendar (1 omès).',
      );

      repository.result = const GoogleCalendarExportResult(
        exported: 0,
        skipped: 0,
      );
      final empty = await viewModel.exportToGoogleCalendar();
      expect(
        _message(empty),
        'No tens cap pla pendent d’exportar a Google Calendar.',
      );

      repository.result = const GoogleCalendarExportResult(
        exported: 2,
        skipped: 1,
        failed: 1,
      );
      final partial = await viewModel.exportToGoogleCalendar();
      expect(
        _message(partial),
        'No s’ha pogut exportar 1 pla a Google Calendar. Exportats: 2. Omesos: 1.',
      );
    },
  );

  test('Handles user cancellation cleanly without error state', () async {
    repository.result = null;

    final result = await viewModel.exportToGoogleCalendar();

    expect(result, isA<GoogleCalendarExportCancelled>());
    expect(_message(result), 'S’ha cancel·lat l’exportació a Google Calendar.');
    expect(viewModel.isExporting, isFalse);
  });

  test(
    'Maps 400, 401, 502 and unexpected errors to Catalan messages',
    () async {
      final cases =
          <
            (
              Object error,
              GoogleCalendarExportErrorCode expectedCode,
              String expectedMessage,
            )
          >[
            (
              const GoogleCalendarExportException(
                GoogleCalendarExportErrorCode.invalidRequest,
              ),
              GoogleCalendarExportErrorCode.invalidRequest,
              'El permís de Google Calendar no és vàlid. Torna-ho a provar.',
            ),
            (
              const GoogleCalendarExportException(
                GoogleCalendarExportErrorCode.unauthorized,
              ),
              GoogleCalendarExportErrorCode.unauthorized,
              'Cal tornar a donar permís a Google Calendar.',
            ),
            (
              const GoogleCalendarExportException(
                GoogleCalendarExportErrorCode.sessionExpired,
              ),
              GoogleCalendarExportErrorCode.sessionExpired,
              'La sessió ha caducat. Torna a iniciar sessió.',
            ),
            (
              const GoogleCalendarExportException(
                GoogleCalendarExportErrorCode.googleUnavailable,
              ),
              GoogleCalendarExportErrorCode.googleUnavailable,
              'Google Calendar no està disponible ara mateix. La teva agenda d’AProp! continua funcionant amb normalitat.',
            ),
            (
              const GoogleCalendarExportException(
                GoogleCalendarExportErrorCode.network,
              ),
              GoogleCalendarExportErrorCode.network,
              'No s’ha pogut connectar per exportar a Google Calendar. Torna-ho a provar.',
            ),
            (
              const GoogleCalendarExportException(
                GoogleCalendarExportErrorCode.authorizationFailed,
              ),
              GoogleCalendarExportErrorCode.authorizationFailed,
              'No hem pogut obtenir el permís de Google Calendar. Torna-ho a provar.',
            ),
            (
              const GoogleCalendarExportException(
                GoogleCalendarExportErrorCode.unavailable,
              ),
              GoogleCalendarExportErrorCode.unavailable,
              'L’exportació a Google Calendar no està configurada en aquesta plataforma.',
            ),
            (
              StateError('unexpected'),
              GoogleCalendarExportErrorCode.unexpected,
              'No hem pogut exportar els plans a Google Calendar. Torna-ho a provar.',
            ),
          ];

      for (final (error, expectedCode, expectedMessage) in cases) {
        repository.onExport = () async => throw error;

        final result = await viewModel.exportToGoogleCalendar();

        expect(
          result,
          isA<GoogleCalendarExportFailure>().having(
            (f) => f.code,
            'code',
            expectedCode,
          ),
        );
        expect(_message(result), expectedMessage);
        expect(viewModel.isExporting, isFalse);
      }
    },
  );

  test(
    'Prevents overlapping export calls while an export is running',
    () async {
      final pending = Completer<GoogleCalendarExportResult?>();
      repository.onExport = () => pending.future;

      final first = viewModel.exportToGoogleCalendar();
      expect(viewModel.isExporting, isTrue);

      final second = await viewModel.exportToGoogleCalendar();
      expect(second, isA<GoogleCalendarExportIgnored>());
      expect(_message(second), isNull);
      expect(repository.exportCalls, 1);

      pending.complete(
        const GoogleCalendarExportResult(exported: 1, skipped: 0),
      );
      final finished = await first;
      expect(finished, isA<GoogleCalendarExportSuccess>());
      expect(viewModel.isExporting, isFalse);
    },
  );

  test(
    'Ignores late completion after dispose without notifying listeners',
    () async {
      final disposable = GoogleCalendarExportViewModel(repository: repository);
      final pending = Completer<GoogleCalendarExportResult?>();
      repository.onExport = () => pending.future;
      var notifications = 0;
      disposable.addListener(() => notifications++);

      final running = disposable.exportToGoogleCalendar();
      final beforeDispose = notifications;
      disposable.dispose();
      pending.complete(
        const GoogleCalendarExportResult(exported: 2, skipped: 0),
      );

      final result = await running;
      expect(result, isA<GoogleCalendarExportIgnored>());
      expect(notifications, beforeDispose);
    },
  );

  test('Formats messages in Spanish and English when locale changes', () async {
    final previous = LocaleController.active;
    addTearDown(() => LocaleController.active = previous);

    LocaleController.active = const Locale('es');
    repository.result = const GoogleCalendarExportResult(
      exported: 2,
      skipped: 1,
    );
    final es = await viewModel.exportToGoogleCalendar();
    expect(
      _message(es),
      'Se han exportado 2 planes a Google Calendar (1 omitido).',
    );

    LocaleController.active = const Locale('en');
    final en = await viewModel.exportToGoogleCalendar();
    expect(_message(en), '2 plans exported to Google Calendar (1 skipped).');
  });

  group('Automatic Google Calendar sync', () {
    final event = GoogleCalendarEventData(
      userId: 'user-1',
      activityId: '42',
      title: 'Jazz al parc',
      startsAt: DateTime(2026, 9, 26),
    );

    test('Manual export never enables automatic sync implicitly', () async {
      final storage = FakeGoogleCalendarLinkStorage();
      final unlinkedVm = GoogleCalendarExportViewModel(
        repository: repository,
        userId: 'user-1',
        linkStorage: storage,
      );
      addTearDown(unlinkedVm.dispose);

      expect(unlinkedVm.isAutoSyncEnabled, isFalse);
      final outcome = await unlinkedVm.exportToGoogleCalendar();
      expect(outcome, isA<GoogleCalendarExportSuccess>());
      expect(unlinkedVm.isAutoSyncEnabled, isFalse);
      expect(storage.values.containsKey('user-1'), isFalse);
      expect(storage.savedWrites, isEmpty);
    });

    test(
      'loadLinkState restores persisted state and ignores stale reads',
      () async {
        final pendingLoad = Completer<bool?>();
        final storage = FakeGoogleCalendarLinkStorage()
          ..onLoad = (_) => pendingLoad.future;
        final vm = GoogleCalendarExportViewModel(
          repository: repository,
          userId: 'user-1',
          linkStorage: storage,
        );
        addTearDown(vm.dispose);

        final loading = vm.loadLinkState();
        // User explicitly enables auto-sync before storage load resolves.
        await vm.setAutoSyncEnabled(true);
        expect(vm.isAutoSyncEnabled, isTrue);

        // Stale load returning false must not overwrite the newer state.
        pendingLoad.complete(false);
        await loading;
        expect(vm.isAutoSyncEnabled, isTrue);

        // Fresh ViewModel loads persisted true.
        final storage2 = FakeGoogleCalendarLinkStorage({'user-1': true});
        final vm2 = GoogleCalendarExportViewModel(
          repository: repository,
          userId: 'user-1',
          linkStorage: storage2,
        );
        addTearDown(vm2.dispose);
        await vm2.loadLinkState();
        expect(vm2.isAutoSyncEnabled, isTrue);
      },
    );

    test('setAutoSyncEnabled toggles sync, respects OAuth cancellation, and keeps opt-out on manual export', () async {
      final storage = FakeGoogleCalendarLinkStorage();
      final vm = GoogleCalendarExportViewModel(
        repository: repository,
        userId: 'user-1',
        linkStorage: storage,
      );
      addTearDown(vm.dispose);

      // Cancelled consent keeps auto-sync disabled.
      repository.result = null;
      final cancelled = await vm.setAutoSyncEnabled(true);
      expect(cancelled, isA<GoogleCalendarExportCancelled>());
      expect(vm.isAutoSyncEnabled, isFalse);

      // Confirmed consent enables auto-sync and exports plans.
      repository.result = const GoogleCalendarExportResult(
        exported: 2,
        skipped: 0,
      );
      final enabled = await vm.setAutoSyncEnabled(true);
      expect(enabled, isA<GoogleCalendarExportSuccess>());
      expect(vm.isAutoSyncEnabled, isTrue);
      expect(storage.values['user-1'], isTrue);

      // Turning off disables auto-sync and persists false.
      final disabled = await vm.setAutoSyncEnabled(false);
      expect(disabled, isA<GoogleCalendarAutoSyncDisabled>());
      expect(
        _message(disabled),
        'S’ha desactivat la sincronització automàtica amb Google Calendar.',
      );
      expect(vm.isAutoSyncEnabled, isFalse);
      expect(storage.values['user-1'], isFalse);

      // Subsequent manual export succeeds without re-enabling opt-out switch.
      final manual = await vm.exportToGoogleCalendar();
      expect(manual, isA<GoogleCalendarExportSuccess>());
      expect(vm.isAutoSyncEnabled, isFalse);
    });

    test('syncEnrolledEvent and syncUnenrolledEvent no-op when unlinked and run when linked', () async {
      expect(await viewModel.syncEnrolledEvent(event), isFalse);
      expect(
        await viewModel.syncUnenrolledEvent(userId: 'user-1', activityId: '42'),
        isFalse,
      );
      expect(repository.syncedEvents, isEmpty);
      expect(repository.removedEvents, isEmpty);

      await viewModel.setAutoSyncEnabled(true);
      expect(viewModel.isAutoSyncEnabled, isTrue);

      expect(await viewModel.syncEnrolledEvent(event), isTrue);
      expect(repository.syncedEvents, [event]);

      expect(
        await viewModel.syncUnenrolledEvent(userId: 'user-1', activityId: '42'),
        isTrue,
      );
      expect(repository.removedEvents, [(userId: 'user-1', activityId: '42')]);
    });

    test(
      'Serializes rapid enroll and unenroll operations for the same activity',
      () async {
        await viewModel.setAutoSyncEnabled(true);
        final order = <String>[];
        final firstCreate = Completer<bool>();
        repository.onSyncEnrolled = (_) async {
          order.add('create-start');
          final result = await firstCreate.future;
          order.add('create-end');
          return result;
        };
        repository.onRemoveUnenrolled = (_, _) async {
          order.add('delete');
          return true;
        };

        final createFuture = viewModel.syncEnrolledEvent(event);
        final deleteFuture = viewModel.syncUnenrolledEvent(
          userId: 'user-1',
          activityId: '42',
        );

        await Future<void>.delayed(Duration.zero);
        expect(order, ['create-start']);

        firstCreate.complete(true);
        expect(await createFuture, isTrue);
        expect(await deleteFuture, isTrue);
        expect(order, ['create-start', 'create-end', 'delete']);
      },
    );

    test('Marks needsReauthorization on expired silent auth and clears via re-authorize or manual re-export; swallows network errors', () async {
      await viewModel.setAutoSyncEnabled(true);

      // Network failure does NOT mark needsReauthorization.
      repository.onSyncEnrolled = (_) async =>
          throw const GoogleCalendarExportException(
            GoogleCalendarExportErrorCode.network,
          );
      expect(await viewModel.syncEnrolledEvent(event), isFalse);
      expect(viewModel.needsReauthorization, isFalse);

      // Silent auth returning false marks needsReauthorization.
      repository.onSyncEnrolled = (_) async => false;
      expect(await viewModel.syncEnrolledEvent(event), isFalse);
      expect(viewModel.needsReauthorization, isTrue);

      // Re-authorizing via setAutoSyncEnabled(true) clears needsReauthorization.
      final reAuthorized = await viewModel.setAutoSyncEnabled(true);
      expect(reAuthorized, isA<GoogleCalendarExportSuccess>());
      expect(viewModel.isAutoSyncEnabled, isTrue);
      expect(viewModel.needsReauthorization, isFalse);

      // Manual re-export also clears needsReauthorization when already linked.
      expect(await viewModel.syncEnrolledEvent(event), isFalse);
      expect(viewModel.needsReauthorization, isTrue);
      final reExport = await viewModel.exportToGoogleCalendar();
      expect(reExport, isA<GoogleCalendarExportSuccess>());
      expect(viewModel.needsReauthorization, isFalse);
    });
  });
}
