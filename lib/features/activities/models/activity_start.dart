import 'activity.dart';

/// When [activity] really starts. Midnight means the hour was not stored
/// (official catalogue and older events, DP-029); the hour, if any, is then
/// in the schedule («20 h», «A les 19.30 h», «19:00 – 21:00»). A non-midnight
/// [Activity.startsAt] is already the local start and wins. Null if the hour
/// is not known.
DateTime? activityStartTime(Activity activity) {
  final start = activity.startsAt;
  if (start.hour != 0 || start.minute != 0) return start;
  // Talaia's schedule describes the astronomical maximum in UTC, not the
  // start of the activity. Do not turn that peak into a local start time.
  if (activity.source == ActivitySource.external) return null;
  final time = scheduleStartHour(activity.schedule);
  if (time == null) return null;
  return DateTime(start.year, start.month, start.day, time.hour, time.minute);
}

/// Whether [activity] has already started at [now] (R8). Without a known
/// hour it only counts once its day is over: asking «Com va anar?» in the
/// morning of an evening concert would be wrong.
bool activityHasStarted(Activity activity, DateTime now) {
  final start = activityStartTime(activity);
  if (start != null) return !start.isAfter(now);
  final day = activity.startsAt;
  return !DateTime(day.year, day.month, day.day + 1).isAfter(now);
}

/// Whether [activity] is over at [now]: its last day (the end day, or the
/// start day for one-day plans) has finished. Permanent activities without an
/// end date never end; an explicit end date takes precedence over that flag.
/// The API still lists one-day events whose date passed when they have no end
/// date, so the app hides them (DP-082).
bool activityHasEnded(Activity activity, DateTime now) {
  if (activity.isPermanent && activity.endsAt == null) return false;
  final last = activity.endsAt ?? activity.startsAt;
  return !DateTime(last.year, last.month, last.day + 1).isAfter(now);
}

/// Whether [activity] spans 2+ civil days apart (exhibitions, festivals). An
/// overnight event (22:00 → 01:00 next day) is a single outing, not multi-day.
bool _isMultiDay(Activity activity) {
  final end = activity.endsAt;
  if (end == null) return false;
  final start = activity.startsAt;
  return DateTime(
    end.year,
    end.month,
    end.day,
  ).isAfter(DateTime(start.year, start.month, start.day + 1));
}

/// Whether [activity] is long-running at [now]: permanent, or multi-day and
/// still open. The Agenda asks about these last so they stay discreet (#367).
bool activityIsLongRunning(Activity activity, DateTime now) =>
    activity.isPermanent ||
    (_isMultiDay(activity) && !activityHasEnded(activity, now));

/// Whether the Agenda may ask «Com va anar?» about [activity] at [now]: any
/// activity that has started (R8), permanent and multi-day ones included, as
/// the card is the only place to answer attendance and rating.
///
/// Trade-off (DP-111): long-running activities are asked too, but the Agenda
/// sorts them last ([activityIsLongRunning]), so with a collapsed card an open
/// exhibition shows only when it is the only pending plan or once expanded.
// TODO(DP-111): confirm whether in-progress attendance should instead live in
// the activity detail screen.
bool activityCanAskAttendance(Activity activity, DateTime now) =>
    activityHasStarted(activity, now);

/// The first hour written in [schedule]: «20 h», «19.30 h», «19:30».
({int hour, int minute})? scheduleStartHour(String? schedule) {
  final text = schedule?.trim();
  if (text == null || text.isEmpty) return null;
  for (final match in _hourPattern.allMatches(text)) {
    final hour = int.parse(match.group(1) ?? match.group(3)!);
    final minute = int.parse(match.group(2) ?? match.group(4) ?? '0');
    if (hour < 24 && minute < 60) return (hour: hour, minute: minute);
  }
  return null;
}

/// «20 h» / «19.30 h» (with the «h»), or «19:30» / «19.30» (two digits for
/// the minutes). Not a number that belongs to a date or a price.
final _hourPattern = RegExp(
  r'(?<![\d.,/])(\d{1,2})(?:[.:](\d{2}))?\s*h(?![a-zàèéíòóú])'
  r'|(?<![\d.,/])(\d{1,2})[.:](\d{2})(?![\d.,/])',
  caseSensitive: false,
);
