import 'package:shared_preferences/shared_preferences.dart';

import 'google_calendar_export_repository.dart';

/// Persists per-account Google Calendar automatic sync state in
/// [SharedPreferences].
// TODO(DP-113): Local per-account storage while the backend has no automatic
// Google Calendar sync preference endpoint on `develop`.
class SharedPreferencesGoogleCalendarLinkStorage
    implements GoogleCalendarLinkStorage {
  const SharedPreferencesGoogleCalendarLinkStorage();

  static String _key(String userId) => 'google_calendar.auto_sync.$userId';

  @override
  Future<bool?> loadAutoSyncEnabled(String userId) async {
    if (userId.isEmpty) return null;
    try {
      final preferences = await SharedPreferences.getInstance();
      return preferences.getBool(_key(userId));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveAutoSyncEnabled(String userId, bool enabled) async {
    if (userId.isEmpty) return;
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool(_key(userId), enabled);
    } catch (_) {
      // Never block calendar actions if local storage is unavailable.
    }
  }
}
