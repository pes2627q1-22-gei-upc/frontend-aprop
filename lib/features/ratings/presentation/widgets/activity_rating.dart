import 'package:flutter/material.dart';

import '../../../activities/models/activity.dart';
import '../../../profile/presentation/widgets/profile_palette.dart';
import '../view_models/rating_view_model.dart';
import 'star_rating_widget.dart';
import '../../../../core/l10n/locale_controller.dart';

/// «Com t’ha anat?» block bound to the shared [RatingViewModel]. The caller
/// decides when an activity can be rated. Once rated, the user can change or
/// delete their own rating.
class ActivityRating extends StatefulWidget {
  const ActivityRating({
    super.key,
    required this.viewModel,
    required this.activityId,
    this.organizer,
  });

  final RatingViewModel viewModel;
  final String activityId;

  /// Creator of a community activity (not the signed-in user): the rating
  /// is then about them (R9). Null for official activities.
  final ActivityCreator? organizer;

  @override
  State<ActivityRating> createState() => _ActivityRatingState();
}

class _ActivityRatingState extends State<ActivityRating> {
  bool _editing = false;

  RatingViewModel get _viewModel => widget.viewModel;
  String get _id => widget.activityId;

  @override
  void initState() {
    super.initState();
    _viewModel.setRatesOrganizer(_id, widget.organizer != null);
  }

  @override
  void didUpdateWidget(covariant ActivityRating oldWidget) {
    super.didUpdateWidget(oldWidget);
    _viewModel.setRatesOrganizer(_id, widget.organizer != null);
  }

  Future<void> _update(int score) async {
    final ok = await _viewModel.update(_id, score);
    // Stay editing after a failure, unless the rating is gone.
    if (mounted) setState(() => _editing = !ok && _viewModel.hasRated(_id));
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.ratingDeleteTitle),
        content: Text(context.l10n.ratingDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _viewModel.remove(_id);
    if (mounted && !_viewModel.hasRated(_id)) setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, child) {
        final rated = _viewModel.hasRated(_id);
        final editing = rated && _editing;
        final busy = _viewModel.isSubmitting(_id);
        final score = _viewModel.scoreFor(_id);
        final error = _viewModel.errorFor(_id);
        // Rated earlier (score unknown): no stars unless the user is editing.
        final showStars = !rated || score != null || editing;
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final palette = theme.extension<ProfilePalette>();
        final ink = palette?.goldInk ?? colors.primary;
        final organizerName = widget.organizer?.name;
        final title = editing
            ? context.l10n.ratingEdit
            : rated
            ? (organizerName == null
                  ? context.l10n.ratingActivityRated
                  : context.l10n.ratingOrganizerRated(organizerName))
            : (organizerName == null
                  ? context.l10n.ratingAsk
                  : context.l10n.ratingOrganizerAsk(organizerName));
        // A soft gold panel at the full width of the card: the stars fit on
        // narrow phones and the question stands apart from the plan details
        // (Issue #377).
        return Container(
          key: const ValueKey('activity-rating-panel'),
          width: double.infinity,
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          decoration: BoxDecoration(
            color: palette?.goldSoft ?? colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (widget.organizer case final organizer?) ...[
                    CircleAvatar(
                      radius: 14,
                      backgroundImage: organizer.avatarAsset == null
                          ? null
                          : AssetImage(organizer.avatarAsset!),
                      child: organizer.avatarAsset == null
                          ? const Icon(Icons.person, size: 16)
                          : null,
                    ),
                    const SizedBox(width: 8),
                  ] else ...[
                    Icon(
                      rated && !editing
                          ? Icons.check_circle_outline_rounded
                          : Icons.auto_awesome_outlined,
                      size: 18,
                      color: ink,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              if (showStars)
                Center(
                  child: StarRatingWidget(
                    score: score,
                    isLoading: busy,
                    isReadOnly: rated && !editing,
                    errorMessage: error,
                    onSelected: (value) => editing
                        ? _update(value)
                        : _viewModel.submit(_id, value),
                  ),
                )
              else if (error != null)
                Text(
                  error,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.error,
                  ),
                ),
              if (rated)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Wrap(
                    children: [
                      if (editing)
                        TextButton(
                          onPressed: busy
                              ? null
                              : () {
                                  _viewModel.clearError(_id);
                                  setState(() => _editing = false);
                                },
                          child: Text(
                            context.l10n.cancel,
                            semanticsLabel: context.l10n.ratingCancelEdit,
                          ),
                        )
                      else
                        TextButton(
                          onPressed: busy
                              ? null
                              : () {
                                  _viewModel.clearError(_id);
                                  setState(() => _editing = true);
                                },
                          child: Text(
                            context.l10n.ratingEditShort,
                            semanticsLabel: context.l10n.ratingEdit,
                          ),
                        ),
                      TextButton(
                        onPressed: busy ? null : _confirmDelete,
                        child: Text(
                          context.l10n.delete,
                          semanticsLabel: context.l10n.ratingDelete,
                        ),
                      ),
                    ],
                  ),
                )
              else
                const SizedBox(height: 6),
            ],
          ),
        );
      },
    );
  }
}
