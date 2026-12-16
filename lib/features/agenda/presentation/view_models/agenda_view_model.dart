import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../../activities/models/activity.dart';
import '../../../activities/models/activity_start.dart';
import '../../../activities/repositories/activity_repository.dart';
import '../../../activities/repositories/enrollment_repository.dart';
import '../../repositories/planned_day_repository.dart';

/// Signed-up plans happening on a single calendar [day], ordered by start time.
class AgendaDayGroup {
  const AgendaDayGroup({required this.day, required this.plans});

  final DateTime day;
  final List<Activity> plans;
}

/// Month calendar and full list of the signed-in user's own plans
/// (confirmed enrollments).
class AgendaViewModel extends ChangeNotifier {
  AgendaViewModel({
    required this.userId,
    required this._enrollmentRepository,
    required this._activityRepository,
    this._plannedDayRepository,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    _selectedDay = today;
    _visibleMonth = DateTime(_selectedDay.year, _selectedDay.month);
  }

  final String userId;
  final EnrollmentRepository _enrollmentRepository;
  final ActivityRepository _activityRepository;
  final PlannedDayRepository? _plannedDayRepository;
  final DateTime Function() _now;

  StreamSubscription<Set<String>>? _subscription;
  final Map<String, Activity> _activityCache = {};
  final Map<String, DateTime> _plannedDays = {};

  /// Last enrolled IDs received, to read their activities again.
  Set<String> _enrolledIds = const {};
  Map<DateTime, List<Activity>> _plansByDay = const {};
  late DateTime _selectedDay;
  late DateTime _visibleMonth;
  bool _isLoading = false;
  bool _hasLoaded = false;
  bool _isDisposed = false;
  int _subscriptionVersion = 0;
  int _resolveRequest = 0;
  String? _errorMessage;

  DateTime get today => _dateOnly(_now());
  DateTime get selectedDay => _selectedDay;

  /// First day of the month shown by the calendar.
  DateTime get visibleMonth => _visibleMonth;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get errorMessage => _errorMessage;

  /// Longest range, in days, that is expanded day by day.
  // TODO(DP-081): 14 is an assumption; longer ranges and permanent activities
  // use a single visit day that defaults to today while ongoing and can be
  // chosen by the user (#368, DP-112).
  static const maxExpandedDays = 14;

  /// Number of days of a short multi-day [activity], or null when it is a
  /// single-day plan or too long to be expanded.
  static int? spanDays(Activity activity) {
    if (activity.isPermanent) return null;
    final end = activity.endsAt;
    if (end == null ||
        _isUnknownDate(activity.startsAt) ||
        _isUnknownDate(end)) {
      return null;
    }
    final start = _dateOnly(activity.startsAt);
    final days = _dateOnly(end).difference(start).inDays + 1;
    return days > 1 && days <= maxExpandedDays ? days : null;
  }

  /// Whether [activity] spans more than [maxExpandedDays] days or is permanent,
  /// so it is placed on a single visit day instead of expanded across every day.
  static bool isLongDuration(Activity activity) {
    if (activity.isPermanent) return true;
    final end = activity.endsAt;
    if (end == null ||
        _isUnknownDate(activity.startsAt) ||
        _isUnknownDate(end)) {
      return false;
    }
    final days =
        _dateOnly(end).difference(_dateOnly(activity.startsAt)).inDays + 1;
    return days > maxExpandedDays;
  }

  /// Selectable date range for picking a visit day for [activity], or null
  /// when the activity is not an active, ongoing/upcoming long-duration plan.
  // TODO(DP-112): Permanent activities offer a two-year picker horizon.
  ({DateTime firstDate, DateTime lastDate})? selectableDateRange(
    Activity activity,
  ) {
    if (!isLongDuration(activity) ||
        activity.isUnavailable ||
        activityHasEnded(activity, _now())) {
      return null;
    }
    final currentDay = today;
    final start = _isUnknownDate(activity.startsAt)
        ? currentDay
        : _dateOnly(activity.startsAt);
    final firstDate = start.isAfter(currentDay) ? start : currentDay;
    final end =
        !activity.isPermanent &&
            activity.endsAt != null &&
            !_isUnknownDate(activity.endsAt!)
        ? _dateOnly(activity.endsAt!)
        : null;
    final lastDate =
        end ?? DateTime(firstDate.year + 2, firstDate.month, firstDate.day);
    if (lastDate.isBefore(firstDate)) return null;
    return (firstDate: firstDate, lastDate: lastDate);
  }

  /// Whether the user can pick or change the planned visit day for [activity].
  bool canChoosePlannedDay(Activity activity) =>
      selectableDateRange(activity) != null;

  /// Valid user-chosen visit day for [activity], or null when none is stored or
  /// the stored date falls outside the activity's range.
  DateTime? plannedDayFor(Activity activity) {
    if (!isLongDuration(activity)) return null;
    final chosen = _plannedDays[activity.id];
    if (chosen == null) return null;
    return _isWithinActivityBounds(activity, chosen) ? chosen : null;
  }

  /// Whether the user has chosen a valid visit day for [activity].
  bool hasChosenPlannedDay(Activity activity) =>
      plannedDayFor(activity) != null;

  /// Initial highlighted date when opening the visit-day picker for [activity].
  DateTime initialPickerDateFor(Activity activity) {
    final range = selectableDateRange(activity);
    final candidate =
        plannedDayFor(activity) ?? _defaultLongDurationDay(activity, today);
    if (range == null) return candidate;
    if (candidate.isBefore(range.firstDate)) return range.firstDate;
    if (candidate.isAfter(range.lastDate)) return range.lastDate;
    return candidate;
  }

  /// Stores [day] as the user's planned visit day for a long-duration
  /// [activityId], moves the plan on the calendar and lists, and persists it
  /// locally when a [PlannedDayRepository] is configured.
  Future<void> setPlannedDay(String activityId, DateTime day) async {
    if (_isDisposed) return;
    final date = _dateOnly(day);
    final activity = _activityCache[activityId];
    if (activity != null &&
        (!isLongDuration(activity) ||
            !_isWithinActivityBounds(activity, date))) {
      return;
    }
    _plannedDays[activityId] = date;
    _selectedDay = date;
    _visibleMonth = DateTime(date.year, date.month);
    if (_hasLoaded) {
      _rebuildPlansByDay();
    }
    notifyListeners();
    try {
      await _plannedDayRepository?.savePlannedDay(
        userId: userId,
        activityId: activityId,
        day: date,
      );
    } catch (_) {
      // Keep the in-session choice even if local persistence fails.
    }
  }

  /// «Dia X de N» position of [activity] on [day], or null for one-day plans.
  ({int day, int of})? dayPosition(Activity activity, DateTime day) {
    final total = spanDays(activity);
    if (total == null) return null;
    final index = _dateOnly(day)
        .difference(_dateOnly(activity.startsAt))
        .inDays;
    return index < 0 || index >= total ? null : (day: index + 1, of: total);
  }

  bool hasPlansOn(DateTime day) => _plansByDay.containsKey(_dateOnly(day));

  bool get hasAnyPlans => _plansByDay.isNotEmpty;

  /// Plans of [day], ordered by start time.
  List<Activity> plansOn(DateTime day) =>
      _plansByDay[_dateOnly(day)] ?? const [];

  /// Plans of the selected day, ordered by start time.
  List<Activity> get selectedDayPlans => _plansByDay[_selectedDay] ?? const [];

  /// Upcoming signed-up plans (from [today] onwards), grouped by day in
  /// chronological order.
  // TODO(DP-081): today stays in upcoming so same-day events (including
  // midnight backend dates per DP-029) and rating blocks remain directly
  // visible below the calendar.
  List<AgendaDayGroup> get upcomingPlanGroups =>
      _groups(upcoming: true, newestFirst: false);

  /// A plan is still "upcoming" if its placed day is today or later, or it
  /// started earlier without an explicit past visit day and has not ended yet.
  bool _isUpcoming(Activity plan, DateTime day, DateTime currentDay) {
    if (!day.isBefore(currentDay)) return true;
    // Expanded plans and explicitly scheduled long-duration plans count on
    // their placed day.
    if (spanDays(plan) != null || hasChosenPlannedDay(plan)) return false;
    if (plan.isPermanent) return true;
    final end = plan.endsAt;
    return end != null && !_dateOnly(end).isBefore(currentDay);
  }

  List<AgendaDayGroup> _groups({
    required bool upcoming,
    required bool newestFirst,
  }) {
    final currentDay = today;
    final days = _plansByDay.keys.toList()
      ..sort((a, b) => newestFirst ? b.compareTo(a) : a.compareTo(b));
    return List.unmodifiable([
      for (final day in days)
        if ([
              for (final p in _plansByDay[day]!)
                if (_isUpcoming(p, day, currentDay) == upcoming) p,
            ]
            case final plans when plans.isNotEmpty)
          AgendaDayGroup(day: day, plans: plans),
    ]);
  }

  /// All upcoming signed-up plans (from [today] onwards), ordered by date and
  /// start time.
  List<Activity> get upcomingPlans => List.unmodifiable([
    for (final group in upcomingPlanGroups) ...group.plans,
  ]);

  /// Past signed-up plans (strictly before [today]), grouped by day with the
  /// most recent day first.
  // TODO(DP-081): past days are grouped newest-first inside a collapsible
  // secondary section below upcoming plans.
  List<AgendaDayGroup> get pastPlanGroups =>
      _groups(upcoming: false, newestFirst: true);

  /// All past signed-up plans (strictly before [today]).
  List<Activity> get pastPlans =>
      List.unmodifiable([for (final group in pastPlanGroups) ...group.plans]);

  /// Plans that «Com va anar?» can ask about, whatever day is selected (#64,
  /// R8, #367): every started plan, newest first, but ongoing multi-day and
  /// permanent ones last so the collapsed card stays discreet (DP-111).
  List<Activity> get startedPlans {
    final now = _now();
    return List.unmodifiable(
      {
        for (final plans in _plansByDay.values)
          for (final plan in plans)
            if (!plan.isWithdrawn && activityCanAskAttendance(plan, now))
              plan.id: plan,
      }.values.toList()..sort((a, b) {
        final longA = activityIsLongRunning(a, now);
        if (longA != activityIsLongRunning(b, now)) return longA ? 1 : -1;
        return b.startsAt.compareTo(a.startsAt);
      }),
    );
  }

  void selectDay(DateTime day) {
    final date = _dateOnly(day);
    if (date == _selectedDay) return;
    _selectedDay = date;
    _visibleMonth = DateTime(date.year, date.month);
    notifyListeners();
  }

  void showPreviousMonth() => _showMonth(-1);

  void showNextMonth() => _showMonth(1);

  void _showMonth(int offset) {
    _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + offset);
    notifyListeners();
  }

  Future<void> load() async {
    if (_isDisposed || _isLoading) return;
    final version = ++_subscriptionVersion;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _subscription?.cancel();
      if (_isDisposed || version != _subscriptionVersion) return;
      // Not awaited: local storage must never delay loading enrollments.
      unawaited(_restorePlannedDays(version));
      _subscription = _enrollmentRepository
          .watchEnrolledActivityIds(userId)
          .listen(
            (ids) => _resolvePlans(ids, version),
            onError: (Object error, StackTrace stackTrace) => _fail(version),
            onDone: () => _fail(version),
          );
    } catch (_) {
      _fail(version);
    }
  }

  Future<void> _restorePlannedDays(int version) async {
    final repository = _plannedDayRepository;
    if (repository == null) return;
    try {
      final loaded = await repository.loadPlannedDays(userId);
      if (_isDisposed || version != _subscriptionVersion) return;
      for (final entry in loaded.entries) {
        _plannedDays.putIfAbsent(entry.key, () => _dateOnly(entry.value));
      }
      if (_hasLoaded) {
        _pruneUnenrolledPlannedDays();
        _rebuildPlansByDay();
        notifyListeners();
      }
    } catch (_) {
      // Keep the plans on their default day if local storage fails.
    }
  }

  /// Reads the activities of the current plans again (e.g. after one of
  /// them has been edited): the cached copies may be out of date.
  Future<void> refreshActivities() async {
    if (_isDisposed || !_hasLoaded) return;
    _activityCache.clear();
    await _resolvePlans(
      _enrolledIds,
      _subscriptionVersion,
      useEnrollmentCache: false,
    );
  }

  Future<void> _resolvePlans(
    Set<String> ids,
    int version, {
    bool useEnrollmentCache = true,
  }) async {
    if (_isDisposed || version != _subscriptionVersion) return;
    _enrolledIds = ids;
    final request = ++_resolveRequest;
    try {
      final enrollmentCache =
          useEnrollmentCache && _enrollmentRepository is EnrolledActivitiesCache
          ? _enrollmentRepository as EnrolledActivitiesCache
          : null;
      final missing = <String>[];
      for (final id in ids) {
        if (_activityCache.containsKey(id)) continue;
        final cached = enrollmentCache?.cachedEnrolledActivity(userId, id);
        if (cached != null) {
          _activityCache[id] = cached;
        } else {
          missing.add(id);
        }
      }
      if (missing.isNotEmpty) {
        final fetched = await Future.wait(
          missing.map(_activityRepository.getActivityById),
        );
        for (final activity in fetched) {
          if (activity != null) _activityCache[activity.id] = activity;
        }
      }
      if (_isStale(version, request)) return;
    } catch (_) {
      if (_isStale(version, request)) return;
      _fail(version);
      return;
    }

    _pruneUnenrolledPlannedDays();
    _rebuildPlansByDay();
    _isLoading = false;
    _hasLoaded = true;
    _errorMessage = null;
    notifyListeners();
  }

  /// Forgets stored days of activities no longer enrolled, so a later
  /// re-enrollment does not resurrect an old day. Storage is not awaited.
  void _pruneUnenrolledPlannedDays() {
    final stale = _plannedDays.keys.where((id) => !_enrolledIds.contains(id));
    for (final id in stale.toList()) {
      _plannedDays.remove(id);
      unawaited(
        (_plannedDayRepository?.clearPlannedDay(
                  userId: userId,
                  activityId: id,
                ) ??
                Future<void>.value())
            .catchError((Object _) {}),
      );
    }
  }

  void _rebuildPlansByDay() {
    final currentDay = today;
    final plansByDay = <DateTime, List<Activity>>{};
    for (final id in _enrolledIds) {
      final activity = _activityCache[id];
      if (activity == null) continue;
      if (isLongDuration(activity)) {
        // Long-duration and permanent plans sit on the user's chosen day, or on
        // today while ongoing (start day when upcoming/ended), so they remain
        // visible in the current month instead of stranded on an old start date.
        final day =
            plannedDayFor(activity) ??
            _defaultLongDurationDay(activity, currentDay);
        plansByDay.putIfAbsent(day, () => []).add(activity);
        continue;
      }
      // Short multi-day plans (festivals) show on every day of their range.
      final start = _dateOnly(activity.startsAt);
      for (var i = 0; i < (spanDays(activity) ?? 1); i++) {
        plansByDay
            .putIfAbsent(
              DateTime(start.year, start.month, start.day + i),
              () => [],
            )
            .add(activity);
      }
    }
    for (final plans in plansByDay.values) {
      plans.sort(_comparePlans);
    }
    _plansByDay = {
      for (final entry in plansByDay.entries)
        entry.key: List.unmodifiable(entry.value),
    };
  }

  static bool _isWithinActivityBounds(Activity activity, DateTime date) {
    if (!_isUnknownDate(activity.startsAt) &&
        date.isBefore(_dateOnly(activity.startsAt))) {
      return false;
    }
    if (!activity.isPermanent) {
      final end = activity.endsAt;
      if (end != null && !_isUnknownDate(end) && date.isAfter(_dateOnly(end))) {
        return false;
      }
    }
    return true;
  }

  static DateTime _defaultLongDurationDay(
    Activity activity,
    DateTime currentDay,
  ) {
    final start = _isUnknownDate(activity.startsAt)
        ? currentDay
        : _dateOnly(activity.startsAt);
    if (activity.isPermanent) {
      return start.isAfter(currentDay) ? start : currentDay;
    }
    final end = activity.endsAt;
    if (end != null && !_isUnknownDate(end)) {
      final endDay = _dateOnly(end);
      if (!start.isAfter(currentDay) && !endDay.isBefore(currentDay)) {
        return currentDay;
      }
    }
    return start;
  }

  static bool _isUnknownDate(DateTime date) =>
      date.year == 1 && date.month == 1 && date.day == 1;

  bool _isStale(int version, int request) =>
      _isDisposed ||
      version != _subscriptionVersion ||
      request != _resolveRequest;

  void _fail(int version) {
    if (_isDisposed || version != _subscriptionVersion) return;
    _resolveRequest++;
    _isLoading = false;
    _errorMessage = currentL10n.agendaLoadError;
    notifyListeners();
  }

  static int _comparePlans(Activity a, Activity b) {
    final timeA = activityStartTime(a) ?? a.startsAt;
    final timeB = activityStartTime(b) ?? b.startsAt;
    final byTime = timeA.compareTo(timeB);
    if (byTime != 0) return byTime;
    return a.id.compareTo(b.id);
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  @override
  void dispose() {
    _isDisposed = true;
    _subscriptionVersion++;
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
