import 'package:flutter/material.dart';

import '../../../activities/models/activity.dart';
import '../../../activities/presentation/formatters/activity_date_formatter.dart';
import '../../../../core/l10n/locale_controller.dart';
import '../view_models/attendance_view_model.dart';

/// «Com va anar?» (fig. 13): the plans that are ready for an attendance
/// answer, whatever day is selected in the Agenda.
class HowDidItGoCard extends StatefulWidget {
  const HowDidItGoCard({
    super.key,
    required this.activities,
    required this.viewModel,
  });

  final List<Activity> activities;
  final AttendanceViewModel viewModel;

  /// Questions shown before «Veure'n més»: showing one keeps the month
  /// calendar visible on initial load on mobile (#367).
  // TODO(DP-111): compact 1-item collapsible layout without a dedicated mockup.
  static const collapsedCount = 1;

  @override
  State<HowDidItGoCard> createState() => _HowDidItGoCardState();
}

class _HowDidItGoCardState extends State<HowDidItGoCard> {
  bool _minimized = false;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final activities = widget.activities;
    final hidden = _expanded
        ? 0
        : activities.length - HowDidItGoCard.collapsedCount;
    final shown = hidden > 0
        ? activities.take(HowDidItGoCard.collapsedCount)
        : activities;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final toggleLabel = _minimized
        ? context.l10n.attendanceExpand
        : context.l10n.attendanceCollapse;
    return Card(
      key: const ValueKey('how-did-it-go'),
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.secondaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, 4, 12, _minimized ? 4 : 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              expanded: !_minimized,
              label: toggleLabel,
              excludeSemantics: true,
              onTap: () => setState(() => _minimized = !_minimized),
              child: InkWell(
                key: const ValueKey('how-did-it-go-toggle'),
                onTap: () => setState(() => _minimized = !_minimized),
                borderRadius: BorderRadius.circular(12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Semantics(
                                  header: true,
                                  child: Text(
                                    context.l10n.attendanceQuestion,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: colors.onSecondaryContainer,
                                        ),
                                  ),
                                ),
                              ),
                              if (activities.length > 1) ...[
                                const SizedBox(width: 8),
                                _PendingCountBadge(count: activities.length),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Tooltip(
                          message: toggleLabel,
                          child: Icon(
                            _minimized ? Icons.expand_more : Icons.expand_less,
                            color: colors.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (!_minimized) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  context.l10n.attendanceHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSecondaryContainer,
                  ),
                ),
              ),
              for (final activity in shown) ...[
                const SizedBox(height: 6),
                _Question(activity: activity, viewModel: widget.viewModel),
              ],
              if (hidden > 0 ||
                  (_expanded &&
                      activities.length > HowDidItGoCard.collapsedCount)) ...[
                Center(
                  child: TextButton.icon(
                    key: const ValueKey('how-did-it-go-more'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      foregroundColor: colors.onSecondaryContainer,
                    ),
                    onPressed: () => setState(() => _expanded = !_expanded),
                    icon: Icon(
                      _expanded ? Icons.expand_less : Icons.expand_more,
                    ),
                    label: Text(
                      _expanded
                          ? context.l10n.attendanceShowLess
                          : context.l10n.attendanceShowMore(hidden),
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _PendingCountBadge extends StatelessWidget {
  const _PendingCountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      key: const ValueKey('how-did-it-go-count'),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Semantics(
          label: context.l10n.attendancePending(count),
          excludeSemantics: true,
          child: Text(
            '$count',
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

class _Question extends StatelessWidget {
  const _Question({required this.activity, required this.viewModel});

  final Activity activity;
  final AttendanceViewModel viewModel;

  /// Sends the answer and says so: the question disappears, and the stars
  /// may be on another day of the calendar.
  Future<void> _answer(BuildContext context, {required bool attended}) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final thanks = attended
        ? context.l10n.attendanceThanksYes(activity.title)
        : context.l10n.attendanceThanksNo;
    final saved = await viewModel.answer(activity.id, attended: attended);
    if (!saved) return;
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(thanks)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final busy = viewModel.isAnswering(activity.id);
    // «Sí» and «No» look the same (CA1): «No» is not a bad rating.
    final answerStyle = FilledButton.styleFrom(
      minimumSize: const Size(0, 48),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      backgroundColor: colors.secondaryContainer,
      foregroundColor: colors.onSecondaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
    final yes = FilledButton(
      key: ValueKey('attendance-yes-${activity.id}'),
      style: answerStyle,
      onPressed: busy ? null : () => _answer(context, attended: true),
      child: Text(context.l10n.attendanceYes, textAlign: TextAlign.center),
    );
    final no = FilledButton(
      key: ValueKey('attendance-no-${activity.id}'),
      style: answerStyle,
      onPressed: busy ? null : () => _answer(context, attended: false),
      child: Text(context.l10n.attendanceNo, textAlign: TextAlign.center),
    );
    final later = TextButton(
      key: ValueKey('attendance-later-${activity.id}'),
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      onPressed: busy ? null : () => viewModel.postpone(activity.id),
      child: Text(context.l10n.attendanceLater),
    );
    return DecoratedBox(
      key: ValueKey('how-did-it-go-${activity.id}'),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final stacked =
                constraints.maxWidth < 300 ||
                MediaQuery.textScalerOf(context).scale(14) > 21;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (stacked) ...[
                  Text(activity.title, style: theme.textTheme.titleSmall),
                  Text(
                    formatActivityDate(activity.startsAt),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  yes,
                  const SizedBox(height: 8),
                  no,
                  const SizedBox(height: 4),
                  Center(child: later),
                ] else ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              activity.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall,
                            ),
                            Text(
                              formatActivityDate(activity.startsAt),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      later,
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: yes),
                      const SizedBox(width: 8),
                      Expanded(child: no),
                    ],
                  ),
                ],
                if (busy)
                  const LinearProgressIndicator()
                else if (viewModel.errorFor(activity.id) case final error?)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      error,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.error),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
