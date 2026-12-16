import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../../profile/presentation/widgets/profile_palette.dart';

/// Five tappable stars. [score] null means not rated; with [isReadOnly] the
/// stars cannot be changed (already rated). While [isLoading] taps are ignored.
///
/// Each star keeps a 48 dp touch target and shrinks only when the parent is
/// narrower than five of them, so it never overflows (Issue #377).
class StarRatingWidget extends StatelessWidget {
  const StarRatingWidget({
    super.key,
    required this.onSelected,
    this.score,
    this.isLoading = false,
    this.isReadOnly = false,
    this.errorMessage,
  });

  final ValueChanged<int> onSelected;
  final int? score;
  final bool isLoading;
  final bool isReadOnly;
  final String? errorMessage;

  static const double _target = 48;
  static const double _loaderSlot = 28;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<ProfilePalette>();
    final filled = palette?.gold ?? theme.colorScheme.primary;
    final empty = palette?.goldInk ?? theme.colorScheme.primary;
    final enabled = !isLoading && !isReadOnly;
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth.isFinite
            ? constraints.maxWidth - (isLoading ? _loaderSlot : 0)
            : double.infinity;
        final slot = math.max(24.0, math.min(_target, available / 5));
        final iconSize = math.min(34.0, slot - 6);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Read-only: announce the rated value once instead of five
                // stars.
                Semantics(
                  container: isReadOnly && score != null,
                  label: isReadOnly && score != null
                      ? context.l10n.ratingScore(score!)
                      : null,
                  excludeSemantics: isReadOnly && score != null,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var star = 1; star <= 5; star++)
                        Semantics(
                          button: true,
                          enabled: enabled,
                          selected: star == score,
                          label: context.l10n.ratingStarLabel(star),
                          value: context.l10n.ratingStarValue(star),
                          excludeSemantics: true,
                          onTap: enabled ? () => onSelected(star) : null,
                          child: IconButton(
                            key: ValueKey('star-$star'),
                            onPressed: enabled ? () => onSelected(star) : null,
                            padding: EdgeInsets.zero,
                            constraints: BoxConstraints.tightFor(
                              width: slot,
                              height: _target,
                            ),
                            iconSize: iconSize,
                            // The slot already is the touch target; do not
                            // pad it back up to 48 dp when it had to shrink.
                            style: const ButtonStyle(
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: Icon(
                              star <= (score ?? 0)
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: star <= (score ?? 0) ? filled : empty,
                            ),
                            // Read-only stars keep their colour instead of
                            // the greyed-out disabled look.
                            disabledColor: star <= (score ?? 0)
                                ? filled
                                : empty,
                          ),
                        ),
                    ],
                  ),
                ),
                if (isLoading)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        semanticsLabel: context.l10n.ratingSaving,
                      ),
                    ),
                  ),
              ],
            ),
            if (errorMessage != null)
              Text(
                errorMessage!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
          ],
        );
      },
    );
  }
}
