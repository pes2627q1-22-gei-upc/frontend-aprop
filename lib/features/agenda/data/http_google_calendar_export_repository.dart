import '../../../core/network/api_client.dart';
import '../../../core/calendar_export/google_calendar_export.dart';
import '../../../core/calendar_export/google_calendar_export_repository.dart';

/// HTTP adapter for `POST /users/me/agenda/export-google`.
///
/// Requests a Google OAuth token with [googleCalendarEventsScope] through
/// [authorizer], sends `{"access-token": "<token>"}` to the backend and parses
/// `{"exported": int, "skipped": int, "failed": int}`. `failed` may be absent
/// and is then `0`. HTTP 502 is returned only when nothing was exported.
class HttpGoogleCalendarExportRepository
    implements GoogleCalendarExportRepository {
  HttpGoogleCalendarExportRepository({
    required this.apiClient,
    required this.authorizer,
  });

  final ApiClient apiClient;
  final GoogleCalendarAuthorizer authorizer;

  static const String _exportPath = 'users/me/agenda/export-google';

  @override
  Future<GoogleCalendarExportResult?> exportAgenda() async {
    final String? accessToken;
    try {
      accessToken = await authorizer.requestAccessToken();
    } on GoogleCalendarExportException {
      rethrow;
    } catch (error) {
      throw GoogleCalendarExportException(
        GoogleCalendarExportErrorCode.authorizationFailed,
        error.toString(),
      );
    }

    if (accessToken == null) return null;
    final trimmedToken = accessToken.trim();
    if (trimmedToken.isEmpty) {
      throw const GoogleCalendarExportException(
        GoogleCalendarExportErrorCode.authorizationFailed,
      );
    }

    try {
      final decoded = await apiClient.postJson(
        _exportPath,
        body: {'access-token': trimmedToken},
      );
      return _parseResult(decoded);
    } on ApiException catch (error) {
      if (error.statusCode == 400) {
        await _clearTokenSafely(trimmedToken);
        throw GoogleCalendarExportException(
          GoogleCalendarExportErrorCode.invalidRequest,
          error.message,
        );
      }
      if (error.statusCode == 401) {
        if (_isFirebaseSessionRejection(error.message)) {
          throw GoogleCalendarExportException(
            GoogleCalendarExportErrorCode.sessionExpired,
            error.message,
          );
        }
        // "google token rejected", or any other 401: the caller is already
        // signed in, so an ambiguous 401 is a rejected Google Calendar token.
        await _clearTokenSafely(trimmedToken);
        throw GoogleCalendarExportException(
          GoogleCalendarExportErrorCode.unauthorized,
          error.message,
        );
      }
      // 502 only when Google Calendar exported nothing.
      if (error.statusCode == 502) {
        throw GoogleCalendarExportException(
          GoogleCalendarExportErrorCode.googleUnavailable,
          error.message,
        );
      }
      if (error.isTimeout || error.isNetworkError) {
        throw GoogleCalendarExportException(
          GoogleCalendarExportErrorCode.network,
          error.message,
        );
      }
      throw GoogleCalendarExportException(
        GoogleCalendarExportErrorCode.unexpected,
        error.message,
      );
    } on GoogleCalendarExportException {
      rethrow;
    } catch (error) {
      throw GoogleCalendarExportException(
        GoogleCalendarExportErrorCode.unexpected,
        error.toString(),
      );
    }
  }

  GoogleCalendarExportResult _parseResult(Object? decoded) {
    if (decoded is! Map<String, Object?>) {
      throw const GoogleCalendarExportException(
        GoogleCalendarExportErrorCode.unexpected,
      );
    }
    final exported = decoded['exported'];
    final skipped = decoded['skipped'];
    final failed = decoded['failed'] ?? 0;
    if (exported is! int ||
        skipped is! int ||
        failed is! int ||
        exported < 0 ||
        skipped < 0 ||
        failed < 0) {
      throw const GoogleCalendarExportException(
        GoogleCalendarExportErrorCode.unexpected,
      );
    }
    return GoogleCalendarExportResult(
      exported: exported,
      skipped: skipped,
      failed: failed,
    );
  }

  /// Firebase auth middleware messages. Anything else on this call, including
  /// `"google token rejected"` and an empty or unknown body, is the Calendar token.
  static const Set<String> _firebaseSessionErrors = {
    'missing bearer token',
    'invalid token',
    'token revoked',
    'user not found',
    'user disabled',
  };

  bool _isFirebaseSessionRejection(String message) =>
      _firebaseSessionErrors.contains(message.trim().toLowerCase());

  Future<void> _clearTokenSafely(String accessToken) async {
    try {
      await authorizer.clearAccessToken(accessToken);
    } catch (_) {
      // Never hide the backend error if local token cache cleanup fails.
    }
  }
}
