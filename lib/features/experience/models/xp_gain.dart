import '../../profile/models/user_profile.dart';

/// Points gained since the previous profile read, and the new level when it
/// changed. Null [newLevel] means the level stayed the same.
class XpGain {
  const XpGain({required this.points, this.newLevel}) : assert(points > 0);

  final int points;
  final ProfileLevel? newLevel;

  bool get leveledUp => newLevel != null;
}

/// 1..5 from the server level, or from [ProfileProgress.level] when the
/// response has no numeric level.
int? experienceLevelRank(ProfileProgress progress) {
  final server = progress.serverLevel;
  if (server != null) return server;
  final level = progress.level;
  if (level == null) return null;
  return level.index + 1;
}

ProfileLevel? experienceLevel(ProfileProgress progress) {
  final rank = experienceLevelRank(progress);
  if (rank == null || rank < 1 || rank > ProfileLevel.values.length) {
    return progress.level;
  }
  return ProfileLevel.values[rank - 1];
}

/// Difference between two own-profile reads. Null when XP did not increase
/// (same total, a retake, or a stale lower read).
XpGain? xpGainBetween(ProfileProgress before, ProfileProgress after) {
  final points = after.experience - before.experience;
  if (points <= 0) return null;
  final previousRank = experienceLevelRank(before);
  final nextRank = experienceLevelRank(after);
  final leveledUp =
      previousRank != null && nextRank != null && nextRank > previousRank;
  return XpGain(
    points: points,
    newLevel: leveledUp ? experienceLevel(after) : null,
  );
}
