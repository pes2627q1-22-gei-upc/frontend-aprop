import 'package:flutter/foundation.dart';

import '../../../../l10n/app_localizations.dart';
import '../../models/google_calendar_export.dart';
import '../../repositories/google_calendar_export_repository.dart';

/// Coordinates unidirectional export of the user's agenda to Google Calendar.
class GoogleCalendarExportViewModel extends ChangeNotifier {
  GoogleCalendarExportViewModel({required this.repository});

  final GoogleCalendarExportRepository repository;

  bool _isExporting = false;
  bool _isDisposed = false;

  bool get isExporting => _isExporting;

  /// Requests OAuth consent if needed and exports pending enrollments to
  /// Google Calendar. Prevents overlapping runs and ignores late results after
  /// disposal.
  Future<GoogleCalendarExportOutcome> exportToGoogleCalendar() async {
    if (_isDisposed || _isExporting) {
      return const GoogleCalendarExportIgnored();
    }

    _isExporting = true;
    notifyListeners();

    try {
      final result = await repository.exportAgenda();
      if (_isDisposed) return const GoogleCalendarExportIgnored();
      if (result == null) return const GoogleCalendarExportCancelled();
      return GoogleCalendarExportSuccess(result);
    } on GoogleCalendarExportException catch (error) {
      if (_isDisposed) return const GoogleCalendarExportIgnored();
      return GoogleCalendarExportFailure(error.code);
    } catch (_) {
      if (_isDisposed) return const GoogleCalendarExportIgnored();
      return const GoogleCalendarExportFailure(
        GoogleCalendarExportErrorCode.unexpected,
      );
    } finally {
      _isExporting = false;
      if (!_isDisposed) notifyListeners();
    }
  }

  /// Formats a user-facing non-blocking message for [outcome].
  ///
  /// When some plans fail, the message is a warning that includes the exported,
  /// skipped and failed counts.
  static String? formatMessage(
    AppLocalizations l10n,
    GoogleCalendarExportOutcome outcome,
  ) => switch (outcome) {
    GoogleCalendarExportIgnored() => null,
    GoogleCalendarExportCancelled() => l10n.googleCalendarExportCancelled,
    GoogleCalendarExportSuccess(:final result) =>
      result.failed > 0
          ? l10n.googleCalendarExportPartialFailure(
              result.failed,
              result.exported,
              result.skipped,
            )
          : switch ((result.exported, result.skipped)) {
              (0, 0) => l10n.googleCalendarExportEmpty,
              (0, final skipped) => l10n.googleCalendarExportAllSkipped(
                skipped,
              ),
              (final exported, 0) => l10n.googleCalendarExportSuccess(exported),
              (final exported, final skipped) =>
                l10n.googleCalendarExportSuccessWithSkipped(
                  exported,
                  l10n.googleCalendarExportSkippedCount(skipped),
                ),
            },
    GoogleCalendarExportFailure(:final code) => switch (code) {
      GoogleCalendarExportErrorCode.invalidRequest =>
        l10n.googleCalendarExportInvalidRequest,
      GoogleCalendarExportErrorCode.unauthorized =>
        l10n.googleCalendarExportUnauthorized,
      GoogleCalendarExportErrorCode.sessionExpired =>
        l10n.googleCalendarExportSessionExpired,
      GoogleCalendarExportErrorCode.googleUnavailable =>
        l10n.googleCalendarExportGoogleUnavailable,
      GoogleCalendarExportErrorCode.network =>
        l10n.googleCalendarExportNetworkError,
      GoogleCalendarExportErrorCode.authorizationFailed =>
        l10n.googleCalendarExportAuthError,
      GoogleCalendarExportErrorCode.unavailable =>
        l10n.googleCalendarExportUnavailable,
      GoogleCalendarExportErrorCode.unexpected =>
        l10n.googleCalendarExportUnexpectedError,
    },
  };

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
