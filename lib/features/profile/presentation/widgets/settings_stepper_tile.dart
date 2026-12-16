import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import 'settings_group.dart';

/// A confirmed whole-number setting changed with − / + buttons.
/// It never previews an unconfirmed write: [value] is the confirmed one.
class SettingsStepperTile extends StatelessWidget {
  const SettingsStepperTile({
    super.key,
    required this.icon,
    required this.title,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.decreaseLabel,
    required this.increaseLabel,
    this.hint,
    this.saving = false,
    this.error,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final String? hint;

  /// Text shown for the confirmed value, e.g. «3 dies».
  final String valueLabel;
  final int value;
  final int min;
  final int max;
  final String decreaseLabel;
  final String increaseLabel;

  /// Null disables both buttons (loading, saving or another write running).
  final ValueChanged<int>? onChanged;
  final bool saving;
  final String? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final canDecrease = onChanged != null && value > min;
    final canIncrease = onChanged != null && value < max;
    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: const ValueKey('advance-days-decrease'),
          tooltip: decreaseLabel,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: canDecrease
              ? () => onChanged!((value - 1).clamp(min, max))
              : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Flexible(
          child: Semantics(
            liveRegion: true,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 56),
              child: Text(
                valueLabel,
                key: const ValueKey('advance-days-value'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ),
        IconButton(
          key: const ValueKey('advance-days-increase'),
          tooltip: increaseLabel,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: canIncrease
              ? () => onChanged!((value + 1).clamp(min, max))
              : null,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
    final label = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsIcon(icon: icon),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.bodyLarge),
              if (hint case final text?) Text(text),
              if (saving)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(context.l10n.settingsSavingChange),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Narrow screens or enlarged text: controls go below the text.
              final stacked =
                  constraints.maxWidth < 380 ||
                  MediaQuery.textScalerOf(context).scale(14) > 18;
              if (stacked) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    label,
                    Align(alignment: Alignment.centerRight, child: controls),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: label),
                  const SizedBox(width: 8),
                  controls,
                ],
              );
            },
          ),
        ),
        if (error case final message?)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    message,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
                TextButton(
                  key: const ValueKey('retry-advance-days'),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: onRetry,
                  child: Text(context.l10n.retry),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
