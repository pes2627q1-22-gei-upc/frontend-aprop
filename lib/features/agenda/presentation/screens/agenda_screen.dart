import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../../activities/models/activity.dart';
import '../../../activities/repositories/activity_repository.dart';
import '../../../activities/repositories/enrollment_repository.dart';
import '../../../attendance/presentation/view_models/attendance_view_model.dart';
import '../../../attendance/presentation/widgets/how_did_it_go_card.dart';
import '../../repositories/planned_day_repository.dart';
import '../formatters/agenda_date_formatter.dart';
import '../view_models/agenda_view_model.dart';
import '../../../../core/calendar_export/google_calendar_export_view_model.dart';
import '../widgets/agenda_day_sheet.dart';
import '../widgets/agenda_plan_card.dart';
import '../widgets/month_calendar.dart';

class AgendaScreen extends StatefulWidget {
  const AgendaScreen({
    super.key,
    required this.userId,
    required this.enrollmentRepository,
    required this.activityRepository,
    required this.onActivitySelected,
    this.plannedDayRepository,
    this.googleCalendarExport,
    this.activitiesChanged,
    this.activityStateChanges,
    this.isActivityWithdrawn,
    this.participationActionBuilder,
    this.ratingBuilder,
    this.attendanceViewModel,
    this.now,
  });

  final String userId;
  final EnrollmentRepository enrollmentRepository;
  final ActivityRepository activityRepository;
  final ValueChanged<String> onActivitySelected;

  /// Optional per-user local storage for chosen visit days of long-duration
  /// and permanent plans (#368).
  final PlannedDayRepository? plannedDayRepository;

  /// Optional Google Calendar exporter (#201). When null, the export action is
  /// hidden.
  /// Shared with Configuració so both entries block each other.
  final GoogleCalendarExportViewModel? googleCalendarExport;

  /// Avisa que alguna activitat ha canviat (p. ex. se n'han desat canvis):
  /// l'Agenda torna a carregar els plans.
  final Listenable? activitiesChanged;

  /// Confirmed session state, so stale DTOs cannot offer attendance while a
  /// detail refresh is pending or has failed. No duplicated state is stored.
  final Listenable? activityStateChanges;
  final bool Function(String activityId)? isActivityWithdrawn;

  /// Enrollment action for each plan, shared with the activity cards, so
  /// unenrolling works and looks the same everywhere.
  final Widget Function(Activity activity)? participationActionBuilder;

  /// Rating block for each plan; the app decides when it can be rated.
  final Widget Function(Activity activity)? ratingBuilder;

  /// Answers to «Com va anar?» (#64). Without it the question is not shown.
  final AttendanceViewModel? attendanceViewModel;
  final DateTime Function()? now;

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  late AgendaViewModel _viewModel;
  ModalBottomSheetRoute<String>? _activeDaySheetRoute;
  bool _showPastPlans = false;

  @override
  void initState() {
    super.initState();
    _viewModel = _createViewModel();
    widget.activitiesChanged?.addListener(_reload);
  }

  void _reload() => _viewModel.refreshActivities();

  @override
  void didUpdateWidget(AgendaScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activitiesChanged != widget.activitiesChanged) {
      oldWidget.activitiesChanged?.removeListener(_reload);
      widget.activitiesChanged?.addListener(_reload);
    }
    if (oldWidget.userId != widget.userId ||
        oldWidget.enrollmentRepository != widget.enrollmentRepository ||
        oldWidget.activityRepository != widget.activityRepository ||
        oldWidget.plannedDayRepository != widget.plannedDayRepository) {
      _closeDaySheet();
      _showPastPlans = false;
      _viewModel.dispose();
      _viewModel = _createViewModel();
    }
  }

  AgendaViewModel _createViewModel() {
    final model = AgendaViewModel(
      userId: widget.userId,
      enrollmentRepository: widget.enrollmentRepository,
      activityRepository: widget.activityRepository,
      plannedDayRepository: widget.plannedDayRepository,
      now: widget.now,
    );
    // Reads whether the started plans were attended («Com va anar?»).
    model.addListener(
      () => widget.attendanceViewModel?.ensureLoaded(
        model.startedPlans
            .where((plan) => widget.isActivityWithdrawn?.call(plan.id) != true)
            .map((plan) => plan.id),
      ),
    );
    return model..load();
  }

  void _closeDaySheet() {
    final route = _activeDaySheetRoute;
    _activeDaySheetRoute = null;
    if (route == null) return;
    // A root modal covers the bottom navigation. Remove only our own route
    // after the current frame if the screen/account disappears underneath it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (route.isActive) route.navigator?.removeRoute(route);
    });
  }

  Future<void> _openDaySheet(DateTime day) async {
    _viewModel.selectDay(day);
    if (_activeDaySheetRoute != null) return;
    final owner = _viewModel;
    final navigator = Navigator.of(context, rootNavigator: true);
    final route = ModalBottomSheetRoute<String>(
      settings: RouteSettings(
        name: '/agenda/day/${day.year}-${day.month}-${day.day}',
      ),
      builder: (_) => AgendaDaySheet(
        day: day,
        viewModel: owner,
        attendanceViewModel: widget.attendanceViewModel,
        ratingBuilder: widget.ratingBuilder,
        isActivityWithdrawn: widget.isActivityWithdrawn,
        onChooseDay: _choosePlannedDay,
      ),
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: navigator.context,
      ),
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      barrierLabel: context.l10n.agendaCloseDaySheet,
    );
    _activeDaySheetRoute = route;
    final String? selectedActivityId;
    try {
      selectedActivityId = await navigator.push<String>(route);
    } finally {
      if (identical(_activeDaySheetRoute, route)) {
        _activeDaySheetRoute = null;
      }
    }
    if (!mounted || !identical(owner, _viewModel)) return;
    if (selectedActivityId != null) {
      widget.onActivitySelected(selectedActivityId);
    }
  }

  @override
  void dispose() {
    _closeDaySheet();
    widget.activitiesChanged?.removeListener(_reload);
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _choosePlannedDay(
    BuildContext pickerContext,
    Activity activity,
  ) async {
    final owner = _viewModel;
    final range = owner.selectableDateRange(activity);
    if (range == null) return;
    final picked = await showDatePicker(
      context: pickerContext,
      initialDate: owner.initialPickerDateFor(activity),
      firstDate: range.firstDate,
      lastDate: range.lastDate,
      currentDate: owner.today,
      helpText: pickerContext.l10n.agendaChooseDayHelp,
    );
    if (picked == null || !mounted || !identical(owner, _viewModel)) return;
    await owner.setPlannedDay(activity.id, picked);
    if (!mounted || !identical(owner, _viewModel)) return;
    // The visit day moved; a sheet still open on the previous day would be empty.
    _closeDaySheet();
  }

  Future<void> _exportToGoogleCalendar() async {
    final exporter = widget.googleCalendarExport;
    if (exporter == null) return;
    final outcome = await exporter.exportToGoogleCalendar();
    if (!mounted || !identical(exporter, widget.googleCalendarExport)) return;
    final message = GoogleCalendarExportViewModel.formatMessage(
      context.l10n,
      outcome,
    );
    if (message == null) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final attendance = widget.attendanceViewModel;
    final exporter = widget.googleCalendarExport;
    return ListenableBuilder(
      listenable: Listenable.merge([
        _viewModel,
        ?attendance,
        ?exporter,
        ?widget.activityStateChanges,
      ]),
      builder: (context, child) {
        final theme = Theme.of(context);
        final selectedDay = _viewModel.selectedDay;
        final pending = attendance == null
            ? const <Activity>[]
            : [
                for (final plan in _viewModel.startedPlans)
                  if (widget.isActivityWithdrawn?.call(plan.id) != true &&
                      (attendance.isPending(plan.id) ||
                          attendance.isAnswering(plan.id) ||
                          attendance.errorFor(plan.id) != null))
                    plan,
              ];
        return ListView(
          key: const PageStorageKey<String>('agenda'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (pending.isNotEmpty && attendance != null) ...[
              HowDidItGoCard(activities: pending, viewModel: attendance),
              const SizedBox(height: 12),
            ],
            MonthCalendar(
              month: _viewModel.visibleMonth,
              selectedDay: selectedDay,
              today: _viewModel.today,
              hasPlansOn: _viewModel.hasPlansOn,
              onDaySelected: _openDaySheet,
              onPreviousMonth: _viewModel.showPreviousMonth,
              onNextMonth: _viewModel.showNextMonth,
            ),
            if (exporter != null) ...[
              const SizedBox(height: 12),
              _GoogleCalendarExportButton(
                isExporting: exporter.isBusy,
                onPressed: exporter.isBusy ? null : _exportToGoogleCalendar,
              ),
              if (exporter.isAutoSyncEnabled) ...[
                const SizedBox(height: 6),
                _GoogleCalendarAutoSyncStatus(
                  needsReauthorization: exporter.needsReauthorization,
                ),
              ],
            ],
            const SizedBox(height: 16),
            ..._buildPlansContent(theme),
          ],
        );
      },
    );
  }

  List<Widget> _buildPlansContent(ThemeData theme) {
    final errorMessage = _viewModel.errorMessage;
    if (errorMessage != null) {
      return [
        Text(errorMessage, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        Center(
          child: FilledButton(
            onPressed: _viewModel.load,
            child: Text(context.l10n.retry),
          ),
        ),
      ];
    }

    if (_viewModel.isLoading || !_viewModel.hasLoaded) {
      return [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: CircularProgressIndicator(
              semanticsLabel: context.l10n.agendaLoading,
            ),
          ),
        ),
      ];
    }

    // TODO(DP-081): full upcoming list grouped by date + collapsible past
    // section below the calendar (deviates from fig. 11 inline day list).
    final upcomingGroups = _viewModel.upcomingPlanGroups;
    final pastGroups = _viewModel.pastPlanGroups;
    final pastCount = _viewModel.pastPlans.length;

    return [
      Semantics(
        header: true,
        child: Text(
          context.l10n.agendaUpcomingTitle,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      const SizedBox(height: 12),
      if (upcomingGroups.isEmpty) ...[
        Text(
          pastGroups.isEmpty
              ? context.l10n.agendaEmptyAll
              : context.l10n.agendaEmptyUpcoming,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 4),
        Text(
          context.l10n.agendaEmptyHint,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
      ] else
        ..._buildDayGroups(theme, upcomingGroups),
      if (pastGroups.isNotEmpty) ...[
        const SizedBox(height: 12),
        Divider(height: 1, color: theme.colorScheme.outlineVariant),
        const SizedBox(height: 8),
        _PastPlansToggle(
          count: pastCount,
          expanded: _showPastPlans,
          onToggle: () => setState(() => _showPastPlans = !_showPastPlans),
        ),
        if (_showPastPlans) ...[
          const SizedBox(height: 12),
          ..._buildDayGroups(theme, pastGroups),
        ],
      ],
    ];
  }

  List<Widget> _buildDayGroups(ThemeData theme, List<AgendaDayGroup> groups) {
    final today = _viewModel.today;
    final colors = theme.colorScheme;
    return [
      for (var i = 0; i < groups.length; i++) ...[
        Semantics(
          header: true,
          child: Text(
            formatAgendaDayHeader(groups[i].day, today: today),
            style: theme.textTheme.titleSmall?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final activity in groups[i].plans) ...[
          AgendaPlanCard(
            key: _viewModel.dayPosition(activity, groups[i].day) == null
                ? ValueKey(activity.id)
                : ValueKey('${activity.id}-${groups[i].day}'),
            activity: activity,
            dayPosition: _viewModel.dayPosition(activity, groups[i].day),
            validityLabel: AgendaViewModel.isLongDuration(activity)
                ? formatAgendaLongDurationHint(activity, today: today)
                : null,
            hasChosenDay: _viewModel.hasChosenPlannedDay(activity),
            onChooseDay:
                widget.isActivityWithdrawn?.call(activity.id) != true &&
                    _viewModel.canChoosePlannedDay(activity)
                ? () => _choosePlannedDay(context, activity)
                : null,
            onTap: () => widget.onActivitySelected(activity.id),
            participationAction: widget.participationActionBuilder?.call(
              activity,
            ),
            rating: widget.ratingBuilder?.call(activity),
          ),
          const SizedBox(height: 12),
        ],
        if (i + 1 < groups.length) const SizedBox(height: 4),
      ],
    ];
  }
}

class _GoogleCalendarExportButton extends StatelessWidget {
  const _GoogleCalendarExportButton({
    required this.isExporting,
    required this.onPressed,
  });

  final bool isExporting;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final label = isExporting
        ? context.l10n.agendaExportingGoogleCalendar
        : context.l10n.agendaExportGoogleCalendar;
    return OutlinedButton(
      key: const ValueKey('agenda-export-google-calendar'),
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isExporting)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                semanticsLabel: label,
              ),
            )
          else
            const Icon(Icons.event_available_outlined, size: 20),
          const SizedBox(width: 8),
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}

class _GoogleCalendarAutoSyncStatus extends StatelessWidget {
  const _GoogleCalendarAutoSyncStatus({required this.needsReauthorization});

  final bool needsReauthorization;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = needsReauthorization
        ? theme.colorScheme.error
        : theme.colorScheme.primary;
    final label = needsReauthorization
        ? context.l10n.googleCalendarAutoSyncNeedsAuth
        : context.l10n.googleCalendarAutoSyncActive;
    return Semantics(
      liveRegion: needsReauthorization,
      child: Row(
        key: const ValueKey('agenda-google-calendar-auto-sync-status'),
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            needsReauthorization
                ? Icons.warning_amber_rounded
                : Icons.sync_outlined,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _PastPlansToggle extends StatelessWidget {
  const _PastPlansToggle({
    required this.count,
    required this.expanded,
    required this.onToggle,
  });

  final int count;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final label = context.l10n.agendaPastSection(count);
    return Semantics(
      button: true,
      expanded: expanded,
      label: label,
      onTap: onToggle,
      excludeSemantics: true,
      child: InkWell(
        key: const ValueKey('agenda-past-toggle'),
        onTap: onToggle,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  expanded ? Icons.expand_less : Icons.expand_more,
                  color: colors.onSurface,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
