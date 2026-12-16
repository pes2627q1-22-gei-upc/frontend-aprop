import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/api_client.dart';
import '../../../core/calendar_export/google_calendar_export.dart';
import '../../../core/calendar_export/google_calendar_export_repository.dart';

/// HTTP adapter for manual export (`POST /users/me/agenda/export-google`) and
/// automatic single-event create/delete directly against Google Calendar API
/// v3 using the same deterministic event ID as the backend.
// TODO(DP-113): Single-event auto-sync talks directly to Google Calendar API v3
// from the client with the user's OAuth token so no backend changes are needed.
class HttpGoogleCalendarExportRepository
    implements GoogleCalendarExportRepository {
  HttpGoogleCalendarExportRepository({
    required this.apiClient,
    required this.authorizer,
    http.Client? googleCalendarClient,
    Uri? googleCalendarBaseUrl,
    this.googleCalendarTimeout = const Duration(seconds: 15),
    DateTime Function()? now,
  }) : _googleCalendarClient = googleCalendarClient ?? http.Client(),
       _googleCalendarBaseUrl =
           googleCalendarBaseUrl ?? Uri.parse(_defaultGoogleCalendarBaseUrl),
       _now = now ?? DateTime.now;

  final ApiClient apiClient;
  final GoogleCalendarAuthorizer authorizer;
  final http.Client _googleCalendarClient;
  final Uri _googleCalendarBaseUrl;
  final Duration googleCalendarTimeout;
  final DateTime Function() _now;

  static const String _exportPath = 'users/me/agenda/export-google';
  static const String _defaultGoogleCalendarBaseUrl =
      'https://www.googleapis.com';
  static const String _calendarEventsPath =
      '/calendar/v3/calendars/primary/events';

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

  @override
  Future<bool> syncEnrolledEvent(GoogleCalendarEventData event) async {
    if (event.userId.trim().isEmpty || event.activityId.trim().isEmpty) {
      return true;
    }
    if (!_isCurrentOrFuture(event)) {
      return true;
    }
    return _runWithSilentToken((token) => _upsertGoogleEvent(token, event));
  }

  @override
  Future<bool> removeUnenrolledEvent({
    required String userId,
    required String activityId,
  }) async {
    if (userId.trim().isEmpty || activityId.trim().isEmpty) {
      return true;
    }
    return _runWithSilentToken(
      (token) =>
          _deleteGoogleEvent(token, userId: userId, activityId: activityId),
    );
  }

  Future<bool> _runWithSilentToken(
    Future<_GoogleCalendarCallStatus> Function(String accessToken) call,
  ) async {
    final firstToken = await _requestSilentToken();
    if (firstToken == null) return false;

    final firstResult = await call(firstToken);
    if (firstResult == _GoogleCalendarCallStatus.ok) return true;

    // A stale cached OAuth token may be rejected by Google Calendar. Clear it
    // and try one silent refresh before asking the user to re-authorize.
    await _clearTokenSafely(firstToken);
    final refreshedToken = await _requestSilentToken();
    if (refreshedToken == null) return false;

    final retryResult = await call(refreshedToken);
    if (retryResult == _GoogleCalendarCallStatus.ok) return true;
    await _clearTokenSafely(refreshedToken);
    return false;
  }

  Future<String?> _requestSilentToken() async {
    try {
      final token = await authorizer.requestAccessToken(interactive: false);
      if (token == null) return null;
      final trimmed = token.trim();
      return trimmed.isEmpty ? null : trimmed;
    } on GoogleCalendarExportException catch (error) {
      if (error.code == GoogleCalendarExportErrorCode.unavailable ||
          error.code == GoogleCalendarExportErrorCode.unauthorized ||
          error.code == GoogleCalendarExportErrorCode.authorizationFailed) {
        return null;
      }
      rethrow;
    } catch (_) {
      return null;
    }
  }

  Future<_GoogleCalendarCallStatus> _upsertGoogleEvent(
    String accessToken,
    GoogleCalendarEventData event,
  ) async {
    final eventId = googleCalendarDeterministicEventId(
      userId: event.userId,
      activityId: event.activityId,
    );
    final startDate = _dateOnly(event.startsAt);
    final exclusiveEnd = _exclusiveEnd(event.startsAt, event.endsAt);
    final description = event.description?.trim();
    final location = event.location?.trim();
    final payload = <String, Object?>{
      'id': eventId,
      'summary': event.title,
      if (description != null && description.isNotEmpty)
        'description': description,
      if (location != null && location.isNotEmpty) 'location': location,
      'start': {'date': _formatIsoDate(startDate)},
      'end': {'date': _formatIsoDate(exclusiveEnd)},
    };

    final createUri = _calendarUri(_calendarEventsPath);
    final createResponse = await _sendGoogleRequest(
      () => _googleCalendarClient.post(
        createUri,
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(payload),
      ),
    );
    if (createResponse.statusCode >= 200 && createResponse.statusCode < 300) {
      return _GoogleCalendarCallStatus.ok;
    }
    if (createResponse.statusCode == 401 || createResponse.statusCode == 403) {
      return _GoogleCalendarCallStatus.unauthorized;
    }
    if (createResponse.statusCode == 409) {
      // Event already exists or is a deleted tombstone from a previous
      // unenrollment: PUT with status "confirmed" updates or restores it.
      final updateUri = _calendarUri(
        '$_calendarEventsPath/${Uri.encodeComponent(eventId)}',
      );
      final updateResponse = await _sendGoogleRequest(
        () => _googleCalendarClient.put(
          updateUri,
          headers: {
            'Authorization': 'Bearer $accessToken',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({...payload, 'status': 'confirmed'}),
        ),
      );
      if (updateResponse.statusCode >= 200 && updateResponse.statusCode < 300) {
        return _GoogleCalendarCallStatus.ok;
      }
      if (updateResponse.statusCode == 401 ||
          updateResponse.statusCode == 403) {
        return _GoogleCalendarCallStatus.unauthorized;
      }
      throw GoogleCalendarExportException(
        GoogleCalendarExportErrorCode.googleUnavailable,
        'Google Calendar update failed (${updateResponse.statusCode})',
      );
    }

    throw GoogleCalendarExportException(
      GoogleCalendarExportErrorCode.googleUnavailable,
      'Google Calendar create failed (${createResponse.statusCode})',
    );
  }

  Future<_GoogleCalendarCallStatus> _deleteGoogleEvent(
    String accessToken, {
    required String userId,
    required String activityId,
  }) async {
    final eventId = googleCalendarDeterministicEventId(
      userId: userId,
      activityId: activityId,
    );
    final deleteUri = _calendarUri(
      '$_calendarEventsPath/${Uri.encodeComponent(eventId)}',
    );
    final response = await _sendGoogleRequest(
      () => _googleCalendarClient.delete(
        deleteUri,
        headers: {'Authorization': 'Bearer $accessToken'},
      ),
    );
    if ((response.statusCode >= 200 && response.statusCode < 300) ||
        response.statusCode == 404 ||
        response.statusCode == 410) {
      return _GoogleCalendarCallStatus.ok;
    }
    if (response.statusCode == 401 || response.statusCode == 403) {
      return _GoogleCalendarCallStatus.unauthorized;
    }
    throw GoogleCalendarExportException(
      GoogleCalendarExportErrorCode.googleUnavailable,
      'Google Calendar delete failed (${response.statusCode})',
    );
  }

  Future<http.Response> _sendGoogleRequest(
    Future<http.Response> Function() send,
  ) async {
    try {
      return await send().timeout(googleCalendarTimeout);
    } on TimeoutException catch (error) {
      throw GoogleCalendarExportException(
        GoogleCalendarExportErrorCode.network,
        error.message,
      );
    } on http.ClientException catch (error) {
      throw GoogleCalendarExportException(
        GoogleCalendarExportErrorCode.network,
        error.message,
      );
    } catch (error) {
      throw GoogleCalendarExportException(
        GoogleCalendarExportErrorCode.network,
        error.toString(),
      );
    }
  }

  Uri _calendarUri(String path) => _googleCalendarBaseUrl.resolve(path);

  bool _isCurrentOrFuture(GoogleCalendarEventData event) {
    final today = _dateOnly(_now());
    final effectiveEnd = _dateOnly(event.endsAt ?? event.startsAt);
    return !effectiveEnd.isBefore(today);
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  /// Google Calendar all-day end date is exclusive (day after inclusive end).
  static DateTime _exclusiveEnd(DateTime start, DateTime? end) {
    final startDay = _dateOnly(start);
    final endDay = end == null ? startDay : _dateOnly(end);
    final inclusiveEnd = endDay.isBefore(startDay) ? startDay : endDay;
    return DateTime(
      inclusiveEnd.year,
      inclusiveEnd.month,
      inclusiveEnd.day + 1,
    );
  }

  static String _formatIsoDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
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

enum _GoogleCalendarCallStatus { ok, unauthorized }
