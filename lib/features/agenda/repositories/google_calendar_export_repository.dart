import '../models/google_calendar_export.dart';

/// Obtains a Google OAuth2 access token authorized for
/// [googleCalendarEventsScope].
///
/// Returns `null` when the user explicitly cancels consent.
abstract interface class GoogleCalendarAuthorizer {
  Future<String?> requestAccessToken();

  /// Evicts a rejected token from local caches so the next attempt prompts or
  /// refreshes authorization.
  Future<void> clearAccessToken(String accessToken);
}

/// Exports the signed-in user's agenda enrollments to Google Calendar.
abstract interface class GoogleCalendarExportRepository {
  /// Requests user consent if needed and triggers the unidirectional export.
  ///
  /// Returns `null` when the user cancels OAuth consent. Throws
  /// [GoogleCalendarExportException] on expected OAuth/API errors.
  Future<GoogleCalendarExportResult?> exportAgenda();
}
