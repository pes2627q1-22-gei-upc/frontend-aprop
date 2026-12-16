import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../models/activity.dart';
import 'activity_badges.dart';

// TODO(DP-094): external badge/star presentation awaits team validation.
/// The same provenance in list, map preview, details and personal agenda.
class ActivitySourceLabel extends StatelessWidget {
  const ActivitySourceLabel({super.key, required this.activity});

  final Activity activity;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    if (activity.source == ActivitySource.external) {
      return Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const ExternalActivityBadge(),
          Text(l10n.actSourceTalaia, style: style),
        ],
      );
    }
    final creator = activity.creator;
    if (activity.source == ActivitySource.community) {
      return creator == null
          ? const SizedBox.shrink()
          : Text(l10n.agendaPublishedBy(creator.name), style: style);
    }
    return Text(l10n.agendaSourceOfficial, style: style);
  }
}
