import '../../../../core/l10n/date_labels.dart';
import '../../../../core/l10n/locale_controller.dart';
import '../../models/activity.dart';
import '../../models/activity_start.dart';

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
/// Amb [short], només la primera línia i retallada. Amb [scheduleOnly], només
/// l'«Horari»: al costat de «Fins al …», l'hora de l'inici semblaria la de
/// tancament.
String? activityTimeLabel(
  Activity activity, {
  bool short = false,
  bool scheduleOnly = false,
}) {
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
  if (scheduleOnly) return null;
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
/// 17.30 h» (amb l'any si no és el de [now]); amb [includeDate], «Dissabte 24
/// d’octubre de 2026 · 17.30 h».
/// Sense hora coneguda, només el dia.
///
/// Sense [includeDate], una activitat de diversos dies que ja ha començat
/// diu fins quan dura («Fins al 31 de desembre · …») i una de permanent,
/// que és permanent (#345): amb la data d'inici semblarien passades.
String formatActivityWhen(
  Activity activity, {
  bool includeDate = false,
  bool includeDayMonth = false,
  DateTime? now,
}) {
  final date = activity.startsAt;
  if (_isUnknownDate(date)) return currentL10n.dateUnknown;
  final today = now ?? DateTime.now();
  final ongoing = includeDate ? null : ongoingActivityLabel(activity, today);
  final day =
      ongoing ??
      (includeDate
          ? formatActivityDate(date)
          : includeDayMonth
          // Cards add the year when it is not the current one, like
          // [ongoingActivityLabel] (Issue #381).
          ? (date.year == today.year
                ? weekdayDateWithoutYear(date)
                : formatActivityDate(date))
          : weekdayName(date.weekday));
  final time = activityTimeLabel(
    activity,
    short: !includeDate,
    scheduleOnly: ongoing != null,
  );
  return time == null ? day : currentL10n.scheduleJoin(day, time);
}

/// «Fins al 31 de desembre» (amb l'any si no és l'actual) per a una activitat
/// de diversos dies que va començar un dia anterior a [now] i encara no ha
/// acabat; «Activitat permanent» per a una de permanent ja començada. Null en
/// la resta de casos, on mana la data d'inici (#345).
String? ongoingActivityLabel(Activity activity, DateTime now) {
  final start = activity.startsAt;
  if (_isUnknownDate(start)) return null;
  final today = DateTime(now.year, now.month, now.day);
  final startDay = DateTime(start.year, start.month, start.day);
  if (!startDay.isBefore(today) || activityHasEnded(activity, now)) {
    return null;
  }
  if (activity.isPermanent) return currentL10n.actPermanent;
  final end = activity.endsAt;
  if (end == null || _isUnknownDate(end)) return null;
  final endDay = end.year == now.year
      ? dateWithoutYear(end)
      : dateWithYear(end);
  return currentL10n.actUntil(endDay);
}

// TODO(DP-037): an unknown start date arrives as Go's zero time (year 1) or,
// since the API change of 15-dic, as `null`; the mapper turns both into
// `unknownEventDate`. Keep that sentinel out of the UI.
bool _isUnknownDate(DateTime date) =>
    date.year == 1 && date.month == 1 && date.day == 1;
