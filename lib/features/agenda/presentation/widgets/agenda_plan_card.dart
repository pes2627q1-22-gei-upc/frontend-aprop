import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../../activities/models/activity.dart';
import '../../../activities/presentation/formatters/activity_categories_formatter.dart';
import '../../../activities/presentation/formatters/activity_date_formatter.dart';
import '../../../activities/presentation/formatters/activity_location_formatter.dart';
import '../../../activities/presentation/widgets/activity_image.dart';
import '../../../activities/presentation/widgets/activity_source_label.dart';
import '../../../activities/presentation/widgets/enrollment_badge.dart';

/// Compact plan of the selected day. The image and the title open the event.
class AgendaPlanCard extends StatelessWidget {
  const AgendaPlanCard({
    super.key,
    required this.activity,
    required this.onTap,
    this.participationAction,
    this.rating,
    this.dayPosition,
    this.validityLabel,
    this.onChooseDay,
    this.hasChosenDay = false,
  });

  final Activity activity;
  final VoidCallback onTap;

  /// The shared enrollment action («Apuntat» and «Desapunta’m»), as in the
  /// activity cards. Without it, only the «Apuntat» badge is shown.
  final Widget? participationAction;

  /// Rating block, shown only for plans the app lets the user rate. It spans
  /// the whole card under the thumbnail.
  final Widget? rating;

  /// «Dia X de N» of a short multi-day plan on the day shown.
  final ({int day, int of})? dayPosition;

  /// Validity range hint for long-duration or permanent plans (e.g. «Fins al
  /// 31 de desembre» or «Activitat permanent»).
  final String? validityLabel;

  /// Opens the visit-day picker for long-duration or permanent plans (#368).
  final VoidCallback? onChooseDay;

  /// Whether the user has already picked a visit day for this plan.
  final bool hasChosenDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final secondaryStyle = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final location = activityLocationLabel(activity);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant),
      ),
      // Tocar qualsevol lloc obre l'activitat; els botons de dins fan la
      // seva acció. Per al lector de pantalla, la imatge i el títol ja són
      // els botons per obrir-la.
      child: InkWell(
        onTap: onTap,
        excludeFromSemantics: true,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: onTap,
                      child: ActivityImage(
                        activity: activity,
                        width: 72,
                        height: 72,
                        semanticLabel: context.l10n.assistantViewActivity(
                          activity.title,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          [
                            ?activityTimeLabel(activity, short: true),
                            activityCategoriesLabel(activity),
                          ].join(' · '),
                          style: secondaryStyle,
                        ),
                        InkWell(
                          onTap: onTap,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 48),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    activity.title,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const Icon(Icons.chevron_right, size: 20),
                              ],
                            ),
                          ),
                        ),
                        if (dayPosition case final position?)
                          Text(
                            context.l10n.agendaDayOfTotal(
                              position.day,
                              position.of,
                            ),
                            style: secondaryStyle?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        else if (validityLabel case final validity?)
                          Text(
                            validity,
                            style: secondaryStyle?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        if (location.isNotEmpty)
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 16,
                                color: colors.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(location, style: secondaryStyle),
                              ),
                            ],
                          ),
                        const SizedBox(height: 4),
                        ActivitySourceLabel(activity: activity),
                        if (onChooseDay case final chooseDay?) ...[
                          const SizedBox(height: 8),
                          // TODO(DP-112): Inline day picker button for
                          // long-duration / permanent plans without a mockup (#368).
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            excludeFromSemantics: true,
                            // Empty onTap only swallows the tap so it does not open the card.
                            onTap: () {},
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Semantics(
                                tooltip: context.l10n.agendaChooseDayTooltip(
                                  activity.title,
                                ),
                                child: FilledButton.tonal(
                                  key: ValueKey(
                                    'agenda-choose-day-${activity.id}',
                                  ),
                                  onPressed: chooseDay,
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size(0, 48),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.edit_calendar_outlined,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          hasChosenDay
                                              ? context.l10n.agendaChangeDay
                                              : context.l10n.agendaChooseDay,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        participationAction ??
                            switch (activity.state) {
                              ActivityState.withdrawn => const WithdrawnBadge(),
                              ActivityState.cancelled => const CancelledBadge(),
                              ActivityState.active => const EnrolledBadge(),
                            },
                      ],
                    ),
                  ),
                ],
              ),
              // Below the thumbnail, at the full width of the card, so the
              // five stars fit on 360 dp phones (Issue #377).
              ?rating,
            ],
          ),
        ),
      ),
    );
  }
}
