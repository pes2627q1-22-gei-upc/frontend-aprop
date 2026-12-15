import '../models/notification_preferences.dart';
import '../models/profile_settings.dart';

/// API IDs are generated; only these protocol names define configurable types.
Map<ProfilePreference, int> notificationPreferenceTypes(Object? decoded) {
  if (decoded is! List<Object?>) {
    throw const FormatException('Expected the notification type catalogue');
  }
  final ids = <int>{};
  final types = <ProfilePreference, int>{};
  for (final item in decoded) {
    if (item is! Map<String, Object?> ||
        item['id'] is! int ||
        (item['id'] as int) <= 0 ||
        item['name'] is! String ||
        (item['name'] as String).trim().isEmpty) {
      throw const FormatException('Invalid notification type');
    }
    final id = item['id'] as int;
    if (!ids.add(id)) {
      throw const FormatException('Duplicate notification type ID');
    }
    final name = (item['name'] as String)
        .trim()
        .toLowerCase()
        .replaceAll('ó', 'o')
        .replaceAll('ò', 'o');
    final preference = switch (name) {
      'recordatori' => ProfilePreference.reminders,
      // TODO(DP-090): accounts created before #207 do not have it allowed.
      'valoracio' => ProfilePreference.ratingReminders,
      'social' => ProfilePreference.social,
      'recomanacio' => ProfilePreference.recommendations,
      'cancelacio' => ProfilePreference.cancellations,
      _ => null,
    };
    if (preference == null) continue;
    if (types.containsKey(preference)) {
      throw const FormatException('Ambiguous notification type');
    }
    types[preference] = id;
  }
  if (types.isEmpty) {
    throw const FormatException('No configurable notification types');
  }
  return Map.unmodifiable(types);
}

/// Parses `notification-before` into whole days, or null if not understood.
///
/// The API contract says `^[0-9]+ days$` (what PATCH accepts), but the server
/// reads it back as `"<m> mons <d> days <u> usecs"`. Both are accepted. Months
/// are ambiguous in days and fractions of a day are not representable, so
/// those return null instead of an invented number (DP-113).
int? parseAdvanceDays(Object? raw) {
  if (raw is! String) return null;
  final text = raw.trim();
  final simple = RegExp(r'^(\d+) days?$').firstMatch(text);
  if (simple != null) return int.tryParse(simple.group(1)!);
  final full = RegExp(r'^(\d+) mons? (\d+) days? (\d+) usecs?$')
      .firstMatch(text);
  if (full == null) return null;
  final months = int.tryParse(full.group(1)!);
  final days = int.tryParse(full.group(2)!);
  final usecs = int.tryParse(full.group(3)!);
  if (months == null || days == null || usecs == null || months != 0) {
    return null;
  }
  const usecsPerDay = 86400 * 1000000;
  if (usecs % usecsPerDay != 0) return null;
  return days + usecs ~/ usecsPerDay;
}

class NotificationPreferencesPayload {
  NotificationPreferencesPayload.fromJson(Object? decoded) {
    if (decoded is! Map<String, Object?> ||
        decoded['id'] is! int ||
        (decoded['id'] as int) <= 0 ||
        decoded['allowed-notif-types'] is! List<Object?>) {
      throw const FormatException('Expected account notification settings');
    }
    settingsId = decoded['id'] as int;
    final allowed = <int>{};
    for (final id in decoded['allowed-notif-types'] as List<Object?>) {
      if (id is! int || id <= 0 || !allowed.add(id)) {
        throw const FormatException('Invalid allowed notification types');
      }
    }
    allowedIds = Set.unmodifiable(allowed);
    advanceDays = parseAdvanceDays(decoded['notification-before']);
  }

  late final int settingsId;
  late final Set<int> allowedIds;

  /// Whole days of notice, or null when absent or not understood.
  late final int? advanceDays;

  NotificationPreferences preferences(Map<ProfilePreference, int> types) =>
      NotificationPreferences({
        for (final entry in types.entries)
          entry.key: allowedIds.contains(entry.value),
      }, advanceDays: advanceDays);
}
