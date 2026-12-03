import 'package:aprop/features/agenda/models/google_calendar_export.dart';
import 'package:aprop/features/agenda/repositories/google_calendar_export_repository.dart';

class FakeGoogleCalendarAuthorizer implements GoogleCalendarAuthorizer {
  FakeGoogleCalendarAuthorizer({this.token = 'google-access-token'});

  String? token;
  Future<String?> Function()? onRequest;
  Future<void> Function(String token)? onClear;
  int requestCount = 0;
  final List<String> clearedTokens = [];

  @override
  Future<String?> requestAccessToken() async {
    requestCount++;
    if (onRequest case final handler?) return handler();
    return token;
  }

  @override
  Future<void> clearAccessToken(String accessToken) async {
    clearedTokens.add(accessToken);
    if (onClear case final handler?) await handler(accessToken);
  }
}

class FakeGoogleCalendarExportRepository
    implements GoogleCalendarExportRepository {
  FakeGoogleCalendarExportRepository({
    this.result = const GoogleCalendarExportResult(exported: 2, skipped: 0),
  });

  GoogleCalendarExportResult? result;
  Future<GoogleCalendarExportResult?> Function()? onExport;
  int exportCalls = 0;

  @override
  Future<GoogleCalendarExportResult?> exportAgenda() async {
    exportCalls++;
    if (onExport case final handler?) return handler();
    return result;
  }
}
