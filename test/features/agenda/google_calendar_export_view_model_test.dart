import 'dart:async';

import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/features/agenda/models/google_calendar_export.dart';
import 'package:aprop/features/agenda/presentation/view_models/google_calendar_export_view_model.dart';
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
}
