import '../../../../core/l10n/date_labels.dart';
import '../../../../core/l10n/locale_controller.dart';
import '../../models/activity.dart';

/// «20.00 h».
String formatActivityTime(DateTime date) => timeOfDay(date);

/// «Dissabte 24 d’octubre de 2026».
String formatActivityDate(DateTime date) {
  if (_isUnknownDate(date)) return currentL10n.dateUnknown;
  return longDate(date);
}

/// Formats an activity date for the active language without changing its time
/// zone.
String formatActivitySchedule(DateTime date, {bool includeDate = false}) {
  if (_isUnknownDate(date)) return currentL10n.dateUnknown;
  final day = includeDate
      ? formatActivityDate(date)
      : weekdayName(date.weekday);
  return currentL10n.scheduleJoin(day, formatActivityTime(date));
}

/// L'hora que es mostra d'una activitat. Si hi ha «Horari», mana el text
/// (l'agenda oficial hi posa l'hora). Si no n'hi ha, es mostra l'hora local
/// de [Activity.startsAt] quan no és mitjanit — també si el text és buit.
/// Mitjanit sense horari és un dia sense hora coneguda: no surt «00.00 h».
/// Amb [short], només la primera línia i retallada.
String? activityTimeLabel(Activity activity, {bool short = false}) {
  // Talaia describes a maximum in UTC, not an opening hour. Compact cards
  // show the calendar date; the detail keeps its full wording and time zone.
  final schedule = activity.source == ActivitySource.external && short
      ? null
      : activity.schedule?.trim();
  if (schedule != null && schedule.isNotEmpty) {
    if (!short) return schedule;
    final line = schedule.split('\n').first.trim();
    return line.length <= _shortScheduleLength
        ? line
        : '${line.substring(0, _shortScheduleLength - 1).trimRight()}…';
  }
  final start = activity.startsAt;
  if (start.hour == 0 && start.minute == 0) return null;
  return formatActivityTime(start);
}

/// Data de fi per a «Fins al …». Si l'hora no és mitjanit, també l'hora local.
String formatActivityEndLabel(DateTime endsAt) {
  final date = dateWithYear(endsAt);
  if (endsAt.hour == 0 && endsAt.minute == 0) return date;
  return currentL10n.scheduleJoin(date, formatActivityTime(endsAt));
}

const _shortScheduleLength = 40;

/// «Dissabte · 17.30 h»; amb [includeDayMonth], «Dissabte 24 d’octubre ·
/// 17.30 h»; amb [includeDate], «Dissabte 24 d’octubre de 2026 · 17.30 h».
/// Sense hora coneguda, només el dia.
String formatActivityWhen(
  Activity activity, {
  bool includeDate = false,
  bool includeDayMonth = false,
}) {
  final date = activity.startsAt;
  if (_isUnknownDate(date)) return currentL10n.dateUnknown;
  final day = includeDate
      ? formatActivityDate(date)
      : includeDayMonth
      ? weekdayDateWithoutYear(date)
      : weekdayName(date.weekday);
  final time = activityTimeLabel(activity, short: !includeDate);
  return time == null ? day : currentL10n.scheduleJoin(day, time);
}

// TODO(DP-037): Go serializes an absent start date as its zero time, year 1.
// Keep that sentinel out of the UI until the API returns explicit nulls.
bool _isUnknownDate(DateTime date) =>
    date.year == 1 && date.month == 1 && date.day == 1;
