/// OAuth scope required to insert AProp! agenda events into Google Calendar.
const String googleCalendarEventsScope =
    'https://www.googleapis.com/auth/calendar.events';

/// Confirmed result returned by `POST /users/me/agenda/export-google`.
///
/// [failed] counts plans Google Calendar did not accept. It is `0` when the
/// backend omits the field. A 502 means nothing was exported.
class GoogleCalendarExportResult {
  const GoogleCalendarExportResult({
    required this.exported,
    required this.skipped,
    this.failed = 0,
  });

  final int exported;
  final int skipped;
  final int failed;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GoogleCalendarExportResult &&
          other.exported == exported &&
          other.skipped == skipped &&
          other.failed == failed;

  @override
  int get hashCode => Object.hash(exported, skipped, failed);

  @override
  String toString() =>
      'GoogleCalendarExportResult(exported: $exported, skipped: $skipped, failed: $failed)';
}

/// Typed failure reasons for Google Calendar OAuth and backend export.
enum GoogleCalendarExportErrorCode {
  invalidRequest,

  /// The Google Calendar access token was rejected. The cached token is cleared
  /// so the next attempt asks for permission again.
  unauthorized,

  /// The Firebase ID token was rejected. The Google Calendar token is kept.
  sessionExpired,
  googleUnavailable,
  network,
  authorizationFailed,
  unavailable,
  unexpected,
}

/// Exception thrown by [GoogleCalendarExportRepository] or
/// [GoogleCalendarAuthorizer] for expected export/OAuth failure modes.
class GoogleCalendarExportException implements Exception {
  const GoogleCalendarExportException(this.code, [this.message]);

  final GoogleCalendarExportErrorCode code;
  final String? message;

  @override
  String toString() => message == null
      ? 'GoogleCalendarExportException($code)'
      : 'GoogleCalendarExportException($code): $message';
}

/// Result of a user-triggered export attempt from a ViewModel.
sealed class GoogleCalendarExportOutcome {
  const GoogleCalendarExportOutcome();
}

final class GoogleCalendarExportSuccess extends GoogleCalendarExportOutcome {
  const GoogleCalendarExportSuccess(this.result);

  final GoogleCalendarExportResult result;
}

final class GoogleCalendarExportCancelled extends GoogleCalendarExportOutcome {
  const GoogleCalendarExportCancelled();
}

final class GoogleCalendarExportFailure extends GoogleCalendarExportOutcome {
  const GoogleCalendarExportFailure(this.code);

  final GoogleCalendarExportErrorCode code;
}

/// Returned when an export was already in progress or the ViewModel was
/// disposed before finishing.
final class GoogleCalendarExportIgnored extends GoogleCalendarExportOutcome {
  const GoogleCalendarExportIgnored();
}
