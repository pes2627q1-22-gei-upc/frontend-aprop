import 'google_calendar_export.dart';

/// Obtains a Google OAuth2 access token authorized for
/// [googleCalendarEventsScope].
///
/// When [interactive] is `true`, prompts for OAuth consent if needed and
/// returns `null` when the user explicitly cancels consent.
/// When [interactive] is `false`, attempts silent token acquisition without
/// showing UI and returns `null` if user interaction is required.
abstract interface class GoogleCalendarAuthorizer {
  Future<String?> requestAccessToken({bool interactive = true});

  /// Evicts a rejected token from local caches so the next attempt prompts or
  /// refreshes authorization.
  Future<void> clearAccessToken(String accessToken);
}

/// Persists per-account automatic Google Calendar sync preference locally.
///
/// Returns `null` when the account has not yet configured auto-sync, `true`
/// when linked/enabled, and `false` when explicitly turned off.
abstract interface class GoogleCalendarLinkStorage {
  Future<bool?> loadAutoSyncEnabled(String userId);

  Future<void> saveAutoSyncEnabled(String userId, bool enabled);
}

/// Exports the signed-in user's agenda enrollments to Google Calendar and
/// automatically syncs single activity enrolments/unenrolments once linked.
abstract interface class GoogleCalendarExportRepository {
  /// Requests user consent if needed and triggers the unidirectional export.
  ///
  /// Returns `null` when the user cancels OAuth consent. Throws
  /// [GoogleCalendarExportException] on expected OAuth/API errors.
  Future<GoogleCalendarExportResult?> exportAgenda();

  /// Silently creates or updates a single enrolled activity in Google Calendar.
  ///
  /// Returns `true` when synced (or skipped because the activity already
  /// ended), or `false` when silent authorization is unavailable and the user
  /// needs to re-authorize manually. Throws [GoogleCalendarExportException] on
  /// network or Google Calendar errors.
  Future<bool> syncEnrolledEvent(GoogleCalendarEventData event);

  /// Silently deletes a single unenrolled activity's event from Google
  /// Calendar.
  ///
  /// Treats missing/already-deleted events (404/410) as idempotent success
  /// (`true`). Returns `false` when silent authorization is unavailable.
  Future<bool> removeUnenrolledEvent({
    required String userId,
    required String activityId,
  });
}
