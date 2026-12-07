import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/user_profile.dart';
import '../formatters/profile_level_formatter.dart';
import 'profile_level_arch.dart';
import 'profile_palette.dart';
import '../../../../core/l10n/locale_controller.dart';

/// «El teu camí cultural» (#67, design B): the five levels as a path of
/// arches and a card with the current level and its reward.
// No XP bar, as in the design (decided in DP-098): the progress is the gold
// stretch towards the next level.
// TODO(DP-098): the arch colours and the omitted texts await the team.
class ProfileProgressSection extends StatelessWidget {
  const ProfileProgressSection({super.key, required this.progress});
  final ProfileProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (progress.level == null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Text(
          context.l10n.xpValue(progress.experience),
          style: theme.textTheme.titleSmall,
        ),
      );
    }
    final current = progress.level!;
    final isMaxLevel = current == ProfileLevel.ambassador;
    final nextTarget = isMaxLevel ? null : progress.nextLevelTarget;
    return Card(
      margin: EdgeInsets.zero,
      // Each level keeps its own description for screen readers.
      semanticContainer: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Wrap: with large text the XP goes below the title.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  context.l10n.profileCulturalPath,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Semantics(
                  label: nextTarget == null
                      ? context.l10n.xpProgressSemantics(progress.experience)
                      : context.l10n.xpProgressOfSemantics(
                          progress.experience,
                          nextTarget,
                        ),
                  child: ExcludeSemantics(
                    child: Text(
                      nextTarget == null
                          ? context.l10n.xpValue(progress.experience)
                          : context.l10n.xpOfTarget(
                              progress.experience,
                              nextTarget,
                            ),
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _LevelPath(progress: progress),
            const SizedBox(height: 16),
            _CurrentLevelCard(progress: progress),
          ],
        ),
      ),
    );
  }
}

class _LevelPath extends StatelessWidget {
  const _LevelPath({required this.progress});
  final ProfileProgress progress;

  static const _archWidth = 44.0;
  static const _currentArchWidth = 52.0;
  static const _archArea = 82.0;

  @override
  Widget build(BuildContext context) {
    final levels = ProfileLevel.values;
    final current = progress.level!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final column = math.max(
          constraints.maxWidth / levels.length,
          MediaQuery.textScalerOf(context).scale(64),
        );
        final path = SizedBox(
          width: column * levels.length,
          child: Stack(
            children: [
              Positioned.fill(
                bottom: null,
                child: SizedBox(
                  height: _archArea,
                  child: CustomPaint(
                    painter: _ConnectorPainter(
                      column: column,
                      y: _currentArchWidth * 1.25 / 2,
                      reached: [
                        for (final level in levels)
                          progress.isLevelReached(level),
                      ],
                      current: current.index,
                      fraction: progress.levelFraction,
                      solid: Theme.of(context).colorScheme.primary,
                      progress: Theme.of(context)
                          .extension<ProfilePalette>()!
                          .gold,
                      pending: Theme.of(context)
                          .extension<ProfilePalette>()!
                          .lockedInk,
                    ),
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final level in levels)
                    SizedBox(
                      width: column,
                      child: _LevelStep(
                        level: level,
                        state: level == current
                            ? ProfileLevelArchState.current
                            : progress.isLevelReached(level)
                            ? ProfileLevelArchState.reached
                            : ProfileLevelArchState.locked,
                        archWidth: level == current
                            ? _currentArchWidth
                            : _archWidth,
                        archArea: _archArea,
                        currentArchWidth: _currentArchWidth,
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
        return column * levels.length > constraints.maxWidth
            ? SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: path,
              )
            : path;
      },
    );
  }
}

class _LevelStep extends StatelessWidget {
  const _LevelStep({
    required this.level,
    required this.state,
    required this.archWidth,
    required this.archArea,
    required this.currentArchWidth,
  });
  final ProfileLevel level;
  final ProfileLevelArchState state;
  final double archWidth;
  final double archArea;
  final double currentArchWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<ProfilePalette>()!;
    final isCurrent = state == ProfileLevelArchState.current;
    final label = Text(
      level.label,
      softWrap: false,
      textAlign: TextAlign.center,
      style: theme.textTheme.labelSmall?.copyWith(
        color: isCurrent
            ? theme.colorScheme.onPrimary
            : state == ProfileLevelArchState.reached
            ? theme.colorScheme.onSurface
            : palette.lockedInk,
        fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
      ),
    );
    return Semantics(
      label:
          '${level.fullLabel}: ${isCurrent
              ? context.l10n.levelStateCurrent
              : state == ProfileLevelArchState.reached
              ? context.l10n.levelStateReached
              : context.l10n.levelStatePending}',
      child: ExcludeSemantics(
        child: Column(
          children: [
            SizedBox(
              height: archArea,
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  // The arch is centred; its corner badge hangs to the right.
                  padding: EdgeInsets.only(
                    left: math.max(14, archWidth * .38) / 2,
                    top: isCurrent
                        ? 0
                        : (currentArchWidth - archWidth) * 1.25 / 2,
                  ),
                  child: ProfileLevelArch(
                    level: level,
                    state: state,
                    width: archWidth,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: isCurrent
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          child: label,
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: label,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The lines between the arches: solid between reached levels, gold from the
/// current one as far as the XP goes, and dashed towards locked ones.
class _ConnectorPainter extends CustomPainter {
  const _ConnectorPainter({
    required this.column,
    required this.y,
    required this.reached,
    required this.current,
    required this.fraction,
    required this.solid,
    required this.progress,
    required this.pending,
  });

  final double column;
  final double y;
  final List<bool> reached;
  final int current;
  final double fraction;
  final Color solid;
  final Color progress;
  final Color pending;

  @override
  void paint(Canvas canvas, Size size) {
    Paint line(Color color, double width) => Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < reached.length - 1; i++) {
      final from = Offset(column * (i + .5), y);
      final to = Offset(column * (i + 1.5), y);
      if (reached[i] && reached[i + 1] && i + 1 <= current) {
        canvas.drawLine(from, to, line(solid, 3));
        continue;
      }
      canvas.drawPath(
        dashedPath(Path()..addPolygon([from, to], false), dash: 4, gap: 4),
        line(pending.withValues(alpha: .5), 2),
      );
      if (i == current) {
        canvas.drawLine(
          from,
          Offset.lerp(from, to, fraction.clamp(0, 1))!,
          line(progress, 3),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_ConnectorPainter old) =>
      old.column != column ||
      old.y != y ||
      old.current != current ||
      old.fraction != fraction ||
      old.solid != solid ||
      old.progress != progress ||
      old.pending != pending ||
      !_sameList(old.reached, reached);

  static bool _sameList(List<bool> a, List<bool> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// «Nivell II · Explorador/a — ETS AQUÍ», with what is left for the next
/// level and the frame this one unlocks.
class _CurrentLevelCard extends StatelessWidget {
  const _CurrentLevelCard({required this.progress});
  final ProfileProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<ProfilePalette>()!;
    final level = progress.level!;
    final isMaxLevel = level == ProfileLevel.ambassador;
    final next = isMaxLevel ? null : ProfileLevel.values[level.index + 1];
    final remaining = isMaxLevel || progress.nextLevelTarget == null
        ? null
        : progress.remainingExperience;
    final levelColor = profileFrameColor(context, level);
    // One announcement for the whole card.
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.goldSoft,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: levelColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  profileLevelIcon(level),
                  color: profileInkOn(levelColor, theme.colorScheme),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 2,
                      children: [
                        Text(
                          context.l10n.profileLevelNumbered(
                            profileLevelNumeral(level),
                            level.label,
                          ),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          // Stored in sentence case so screen readers do not
                          // spell it out; shown in capitals as in the design.
                          context.l10n.profileYouAreHere.toUpperCase(),
                          semanticsLabel: context.l10n.profileYouAreHere,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: palette.goldInk,
                            fontWeight: FontWeight.bold,
                            letterSpacing: .8,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isMaxLevel
                          ? context.l10n.xpMaxLevel
                          : remaining == null
                          ? context.l10n.xpStart
                          : context.l10n.xpRemainingForLevel(
                              remaining,
                              next!.fullLabel,
                            ),
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.military_tech_outlined,
                          size: 16,
                          color: palette.goldInk,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            context.l10n.profileRewardShort(level.frameLabel),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: palette.goldInk,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
