import 'package:flutter/material.dart';

/// Colors are supplied exclusively by AppTheme.
class ProfilePalette extends ThemeExtension<ProfilePalette> {
  const ProfilePalette({
    required this.gold,
    required this.goldSoft,
    required this.goldInk,
    required this.lockedBackground,
    required this.lockedInk,
    required this.frameBlue,
    required this.framePurple,
  });
  final Color gold;
  final Color goldSoft;
  final Color goldInk;
  final Color lockedBackground;
  final Color lockedInk;

  /// Frames of Aventurer/a and Descobridor/a (#67); the others come from the
  /// colour scheme and [gold].
  final Color frameBlue;
  final Color framePurple;

  @override
  ProfilePalette copyWith({
    Color? gold,
    Color? goldSoft,
    Color? goldInk,
    Color? lockedBackground,
    Color? lockedInk,
    Color? frameBlue,
    Color? framePurple,
  }) => ProfilePalette(
    gold: gold ?? this.gold,
    goldSoft: goldSoft ?? this.goldSoft,
    goldInk: goldInk ?? this.goldInk,
    lockedBackground: lockedBackground ?? this.lockedBackground,
    lockedInk: lockedInk ?? this.lockedInk,
    frameBlue: frameBlue ?? this.frameBlue,
    framePurple: framePurple ?? this.framePurple,
  );

  @override
  ProfilePalette lerp(covariant ProfilePalette? other, double t) {
    if (other == null) return this;
    return ProfilePalette(
      gold: Color.lerp(gold, other.gold, t)!,
      goldSoft: Color.lerp(goldSoft, other.goldSoft, t)!,
      goldInk: Color.lerp(goldInk, other.goldInk, t)!,
      lockedBackground: Color.lerp(
        lockedBackground,
        other.lockedBackground,
        t,
      )!,
      lockedInk: Color.lerp(lockedInk, other.lockedInk, t)!,
      frameBlue: Color.lerp(frameBlue, other.frameBlue, t)!,
      framePurple: Color.lerp(framePurple, other.framePurple, t)!,
    );
  }
}
