import 'package:aprop/core/calendar_export/google_calendar_export.dart';
import 'package:aprop/core/calendar_export/google_calendar_export_repository.dart';

class FakeGoogleCalendarAuthorizer implements GoogleCalendarAuthorizer {
  FakeGoogleCalendarAuthorizer({
    this.token = 'google-access-token',
    String? silentToken,
  }) : _silentTokenSet = silentToken != null,
       _silentToken = silentToken;

  String? token;
  bool _silentTokenSet;
  String? _silentToken;
  set silentToken(String? value) {
    _silentTokenSet = true;
    _silentToken = value;
  }

  Future<String?> Function()? onRequest;
  Future<String?> Function(bool interactive)? onRequestWithMode;
  Future<void> Function(String token)? onClear;
  int requestCount = 0;
  final List<bool> interactiveCalls = [];
  final List<String> clearedTokens = [];

  @override
  Future<String?> requestAccessToken({bool interactive = true}) async {
    requestCount++;
    interactiveCalls.add(interactive);
    if (onRequestWithMode case final handler?) return handler(interactive);
    if (onRequest case final handler?) return handler();
    if (!interactive && _silentTokenSet) return _silentToken;
    return token;
  }

  @override
  Future<void> clearAccessToken(String accessToken) async {
    clearedTokens.add(accessToken);
    if (onClear case final handler?) await handler(accessToken);
  }
}

class FakeGoogleCalendarLinkStorage implements GoogleCalendarLinkStorage {
  FakeGoogleCalendarLinkStorage([Map<String, bool>? initial]) {
    if (initial != null) values.addAll(initial);
  }

  final Map<String, bool> values = {};
  Future<bool?> Function(String userId)? onLoad;
  Future<void> Function(String userId, bool enabled)? onSave;
  final List<(String userId, bool enabled)> savedWrites = [];

  @override
  Future<bool?> loadAutoSyncEnabled(String userId) async {
    if (onLoad case final handler?) return handler(userId);
    return values[userId];
  }

  @override
  Future<void> saveAutoSyncEnabled(String userId, bool enabled) async {
    savedWrites.add((userId, enabled));
    if (onSave case final handler?) {
      await handler(userId, enabled);
      return;
    }
    values[userId] = enabled;
  }
}

class FakeGoogleCalendarExportRepository
    implements GoogleCalendarExportRepository {
  FakeGoogleCalendarExportRepository({
    this.result = const GoogleCalendarExportResult(exported: 2, skipped: 0),
    this.syncResult = true,
    this.removeResult = true,
  });

  GoogleCalendarExportResult? result;
  Future<GoogleCalendarExportResult?> Function()? onExport;
  int exportCalls = 0;

  bool syncResult;
  Future<bool> Function(GoogleCalendarEventData event)? onSyncEnrolled;
  final List<GoogleCalendarEventData> syncedEvents = [];

  bool removeResult;
  Future<bool> Function(String userId, String activityId)? onRemoveUnenrolled;
  final List<({String userId, String activityId})> removedEvents = [];

  @override
  Future<GoogleCalendarExportResult?> exportAgenda() async {
    exportCalls++;
    if (onExport case final handler?) return handler();
    return result;
  }

  @override
  Future<bool> syncEnrolledEvent(GoogleCalendarEventData event) async {
    syncedEvents.add(event);
    if (onSyncEnrolled case final handler?) return handler(event);
    return syncResult;
  }

  @override
  Future<bool> removeUnenrolledEvent({
    required String userId,
    required String activityId,
  }) async {
    removedEvents.add((userId: userId, activityId: activityId));
    if (onRemoveUnenrolled case final handler?) {
      return handler(userId, activityId);
    }
    return removeResult;
  }
}
