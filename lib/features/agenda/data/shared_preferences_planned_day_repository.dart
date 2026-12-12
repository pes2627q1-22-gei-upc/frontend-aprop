import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../repositories/planned_day_repository.dart';

/// Persists per-account planned Agenda visit days in [SharedPreferences].
// TODO(DP-109): Local per-user storage until the backend enrollment contract
// persists a chosen visit date for long-duration activities.
class SharedPreferencesPlannedDayRepository implements PlannedDayRepository {
  const SharedPreferencesPlannedDayRepository();

  static String _key(String userId) => 'agenda.planned_days.$userId';

  @override
  Future<Map<String, DateTime>> loadPlannedDays(String userId) async {
    if (userId.isEmpty) return const {};
    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString(_key(userId));
      if (raw == null || raw.isEmpty) return const {};
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return const {};
      final result = <String, DateTime>{};
      for (final entry in decoded.entries) {
        final value = entry.value;
        if (value is! String) continue;
        final parsed = _parseDateOnly(value);
        if (parsed != null) result[entry.key] = parsed;
      }
      return Map.unmodifiable(result);
    } catch (_) {
      return const {};
    }
  }

  @override
  Future<void> savePlannedDay({
    required String userId,
    required String activityId,
    required DateTime day,
  }) async {
    if (userId.isEmpty || activityId.isEmpty) return;
    try {
      final preferences = await SharedPreferences.getInstance();
      final current = Map<String, String>.from(
        _readRawMap(preferences, userId),
      );
      current[activityId] = _formatDateOnly(day);
      await preferences.setString(_key(userId), jsonEncode(current));
    } catch (_) {
      // Never block the user if local storage is unavailable.
    }
  }

  @override
  Future<void> clearPlannedDay({
    required String userId,
    required String activityId,
  }) async {
    if (userId.isEmpty || activityId.isEmpty) return;
    try {
      final preferences = await SharedPreferences.getInstance();
      final current = Map<String, String>.from(
        _readRawMap(preferences, userId),
      );
      if (current.remove(activityId) == null) return;
      if (current.isEmpty) {
        await preferences.remove(_key(userId));
      } else {
        await preferences.setString(_key(userId), jsonEncode(current));
      }
    } catch (_) {
      // Never block the user if local storage is unavailable.
    }
  }

  static Map<String, String> _readRawMap(
    SharedPreferences preferences,
    String userId,
  ) {
    final raw = preferences.getString(_key(userId));
    if (raw == null || raw.isEmpty) return const {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, Object?>) return const {};
    return {
      for (final entry in decoded.entries)
        if (entry.value is String) entry.key: entry.value! as String,
    };
  }

  static String _formatDateOnly(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static DateTime? _parseDateOnly(String value) {
    final parts = value.split('-');
    if (parts.length != 3) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return null;
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    final parsed = DateTime(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      return null;
    }
    return parsed;
  }
}
