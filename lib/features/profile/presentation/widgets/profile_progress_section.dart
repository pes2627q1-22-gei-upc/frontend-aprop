import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/user_profile.dart';
import '../formatters/profile_level_formatter.dart';
import 'profile_header.dart';
import 'profile_palette.dart';
import '../../../../core/l10n/locale_controller.dart';

class ProfileProgressSection extends StatelessWidget {
  const ProfileProgressSection({super.key, required this.progress});
  final ProfileProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<ProfilePalette>()!;
    if (progress.level == null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Text(
          context.l10n.xpValue(progress.experience),
          style: theme.textTheme.titleSmall,
        ),
      );
    }
    final levels = ProfileLevel.values;
    final isMaxLevel = progress.level == ProfileLevel.ambassador;
    final next = isMaxLevel ? null : levels[progress.level!.index + 1];
    final nextTarget = isMaxLevel ? null : progress.nextLevelTarget;
    final remaining = nextTarget == null ? null : progress.remainingExperience;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = math.max(
              constraints.maxWidth / levels.length,
              MediaQuery.textScalerOf(context).scale(100),
            );
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final level in levels)
                    SizedBox(
                      width: width,
                      child: _LevelBadge(
                        level: level,
                        current: progress.level!,
                        reached: progress.isLevelReached(level),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            Text(
              nextTarget == null
                  ? context.l10n.xpValue(progress.experience)
                  : context.l10n.xpOfTarget(progress.experience, nextTarget),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              isMaxLevel
                  ? context.l10n.xpMaxLevel
                  : remaining == null
                  ? context.l10n.xpStart
                  : context.l10n.xpRemainingForLevel(
                      remaining,
                      next!.fullLabel,
                    ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress.fraction,
            minHeight: 8,
            backgroundColor: palette.lockedBackground,
            semanticsLabel: nextTarget == null
                ? context.l10n.xpProgressSemantics(progress.experience)
                : context.l10n.xpProgressOfSemantics(
                    progress.experience,
                    nextTarget,
                  ),
          ),
        ),
        const SizedBox(height: 12),
        _Reward(
          icon: Icons.check_circle_outline,
          text: context.l10n.profileRewardCurrent(progress.level!.frameLabel),
        ),
        if (next != null)
          _Reward(
            icon: Icons.flag_outlined,
            text: context.l10n.profileRewardNext(
              next.fullLabel,
              next.frameLabel,
            ),
          ),
      ],
    );
  }
}

class _LevelBadge extends StatelessWidget {
  const _LevelBadge({
    required this.level,
    required this.current,
    required this.reached,
  });
  final ProfileLevel level;
  final ProfileLevel current;
  final bool reached;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<ProfilePalette>()!;
    final isCurrent = level == current;
    final foreground = reached ? palette.goldInk : palette.lockedInk;
    final icon = reached ? profileLevelIcon(level) : Icons.lock_outline;
    return Semantics(
      label:
          '${level.fullLabel}: ${isCurrent
              ? context.l10n.levelStateCurrent
              : reached
              ? context.l10n.levelStateReached
              : context.l10n.levelStatePending}',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isCurrent
                        ? theme.colorScheme.primary
                        : reached
                        ? palette.gold
                        : palette.lockedBackground,
                    width: 2,
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCurrent
                        ? palette.gold
                        : reached
                        ? palette.goldSoft
                        : palette.lockedBackground,
                  ),
                  child: Icon(icon, color: foreground, size: 26),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                level.label,
                softWrap: false,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isCurrent
                      ? theme.colorScheme.primary
                      : reached
                      ? theme.colorScheme.onSurface
                      : palette.lockedInk,
                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Reward extends StatelessWidget {
  const _Reward({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 6),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
