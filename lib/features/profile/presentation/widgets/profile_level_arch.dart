import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/user_profile.dart';
import 'profile_palette.dart';

enum ProfileLevelArchState { reached, current, locked }

/// Roman numeral of each level, as in the profile design (#67).
String profileLevelNumeral(ProfileLevel level) =>
    const ['I', 'II', 'III', 'IV', 'V'][level.index];

/// The colour that reads best on [fill]: the surface or its ink.
Color profileInkOn(Color fill, ColorScheme colors) {
  double contrast(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    return (math.max(la, lb) + .05) / (math.min(la, lb) + .05);
  }

  return contrast(fill, colors.surface) >= contrast(fill, colors.onSurface)
      ? colors.surface
      : colors.onSurface;
}

/// A level of the cultural path (#67, design B): an arch in the colour of the
/// frame the level unlocks. Reached ones are filled, the current one has a
/// gold edge and locked ones are dotted, with a lock.
class ProfileLevelArch extends StatelessWidget {
  const ProfileLevelArch({
    super.key,
    required this.level,
    required this.state,
    this.width = 46,
    this.showNumeral = true,
    this.showCorner = true,
  });

  final ProfileLevel level;
  final ProfileLevelArchState state;
  final double width;
  final bool showNumeral;
  final bool showCorner;

  double get height => width * 1.25;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final palette = theme.extension<ProfilePalette>()!;
    final levelColor = profileFrameColor(context, level);
    final locked = state == ProfileLevelArchState.locked;
    final fill = locked ? palette.lockedBackground : levelColor;
    final ink = locked ? levelColor : profileInkOn(fill, colors);
    final numeralSize = math.max(16.0, width * .42);
    final cornerSize = math.max(14.0, width * .38);
    return SizedBox(
      width: width + cornerSize / 2,
      height: height + (showNumeral ? numeralSize / 2 : 0),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            top: 0,
            width: width,
            height: height,
            child: CustomPaint(
              painter: _ArchPainter(
                fill: fill,
                edge: state == ProfileLevelArchState.current
                    ? palette.gold
                    : levelColor,
                edgeWidth: state == ProfileLevelArchState.current ? 3 : 1.5,
                dotted: locked,
                inner: ink.withValues(alpha: locked ? .35 : .5),
              ),
              child: Center(
                child: Icon(
                  profileLevelIcon(level),
                  size: width * .44,
                  color: ink,
                ),
              ),
            ),
          ),
          if (showNumeral)
            Positioned(
              left: (width - numeralSize) / 2,
              top: height - numeralSize / 2,
              child: Container(
                width: numeralSize,
                height: numeralSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: state == ProfileLevelArchState.current
                        ? palette.gold
                        : levelColor,
                    width: 1.5,
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Text(
                      profileLevelNumeral(level),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: locked ? levelColor : colors.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (showCorner && state != ProfileLevelArchState.current)
            Positioned(
              right: 0,
              top: -cornerSize / 4,
              child: Container(
                width: cornerSize,
                height: cornerSize,
                decoration: BoxDecoration(
                  color: locked ? palette.lockedBackground : colors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.surface, width: 1.5),
                ),
                child: Icon(
                  locked ? Icons.lock_outline : Icons.check,
                  size: cornerSize * .62,
                  color: locked ? palette.lockedInk : colors.onPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A rectangle with a round top, like a door: the shape of the level badges.
Path profileArchPath(Rect rect) {
  final radius = rect.width / 2;
  return Path()..addRRect(
    RRect.fromRectAndCorners(
      rect,
      topLeft: Radius.circular(radius),
      topRight: Radius.circular(radius),
      bottomLeft: const Radius.circular(6),
      bottomRight: const Radius.circular(6),
    ),
  );
}

/// [path] in dashes of [dash] separated by [gap].
Path dashedPath(Path path, {double dash = 3, double gap = 3}) {
  final result = Path();
  for (final metric in path.computeMetrics()) {
    for (var start = 0.0; start < metric.length; start += dash + gap) {
      result.addPath(
        metric.extractPath(start, math.min(start + dash, metric.length)),
        Offset.zero,
      );
    }
  }
  return result;
}

class _ArchPainter extends CustomPainter {
  const _ArchPainter({
    required this.fill,
    required this.edge,
    required this.edgeWidth,
    required this.dotted,
    required this.inner,
  });

  final Color fill;
  final Color edge;
  final double edgeWidth;
  final bool dotted;
  final Color inner;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = profileArchPath((Offset.zero & size).deflate(edgeWidth / 2));
    canvas.drawPath(outer, Paint()..color = fill);
    final edgePaint = Paint()
      ..color = edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = edgeWidth;
    canvas.drawPath(dotted ? dashedPath(outer) : outer, edgePaint);
    final innerPath = profileArchPath((Offset.zero & size).deflate(5));
    canvas.drawPath(
      innerPath,
      Paint()
        ..color = inner
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_ArchPainter old) =>
      old.fill != fill ||
      old.edge != edge ||
      old.edgeWidth != edgeWidth ||
      old.dotted != dotted ||
      old.inner != inner;
}

/// Icon of each level badge, shared by the header, the progress and «Decora».
IconData profileLevelIcon(ProfileLevel level) => switch (level) {
  ProfileLevel.curious => Icons.visibility_outlined,
  ProfileLevel.explorer => Icons.explore_outlined,
  ProfileLevel.adventurer => Icons.hiking,
  ProfileLevel.discoverer => Icons.travel_explore,
  ProfileLevel.ambassador => Icons.workspace_premium_outlined,
};

/// Colour of the photo frame each level unlocks (#67), from the theme.
Color profileFrameColor(BuildContext context, ProfileLevel level) {
  final theme = Theme.of(context);
  final palette = theme.extension<ProfilePalette>()!;
  return switch (level) {
    ProfileLevel.curious => theme.colorScheme.primary,
    ProfileLevel.explorer => theme.colorScheme.secondary,
    ProfileLevel.adventurer => palette.frameBlue,
    ProfileLevel.discoverer => palette.framePurple,
    ProfileLevel.ambassador => palette.gold,
  };
}
