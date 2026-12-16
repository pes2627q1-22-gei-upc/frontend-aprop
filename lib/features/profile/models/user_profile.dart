import '../../activities/models/activity.dart';

enum ProfileLevel { curious, explorer, adventurer, discoverer, ambassador }

/// A confirmed attendance projection, not an enrollment inferred from a date.
class CompletedPlan {
  CompletedPlan({required this.activity, this.rating}) {
    if (rating != null && (rating! < 1 || rating! > 5)) {
      throw ArgumentError.value(rating, 'rating', 'Must be between 1 and 5');
    }
  }

  final Activity activity;
  final int? rating;
}

/// XP thresholds and the current level are supplied by the repository.
class ProfileProgress {
  const ProfileProgress({
    required this.level,
    required this.experience,
    this.nextLevelTarget,
    this.serverLevel,
    this.currentLevelExperience,
    this.unlockedLevels,
    this.activeBadge,
  }) : assert(experience >= 0),
       assert(nextLevelTarget == null || nextLevelTarget > 0),
       assert(currentLevelExperience == null || currentLevelExperience >= 0);

  final ProfileLevel? level;
  final int experience;

  /// Absolute XP required for the next level (`next-level-experience`).
  /// Null at the maximum level, or when the server did not send a threshold.
  final int? nextLevelTarget;

  final int? serverLevel;

  /// Floor of the current level (`current-level-experience`): the XP at
  /// which it was reached. Missing means 0.
  final int? currentLevelExperience;

  /// Badges the server marked `unlocked`. Null means every level up to
  /// [level] counts as reached (demo data and responses without `badges`).
  final Set<ProfileLevel>? unlockedLevels;

  /// Badge the person chose to show (`active-badge`, #67). Null means the
  /// profile shows the badge of the current [level].
  final ProfileLevel? activeBadge;

  /// Badge, frame and title shown on the profile: the chosen one while it is
  /// still unlocked, otherwise the current level.
  ProfileLevel? get displayedBadge => switch (activeBadge) {
    final badge? when isLevelReached(badge) => badge,
    _ => level,
  };

  ProfileProgress withActiveBadge(ProfileLevel? badge) => ProfileProgress(
    level: level,
    experience: experience,
    nextLevelTarget: nextLevelTarget,
    serverLevel: serverLevel,
    currentLevelExperience: currentLevelExperience,
    unlockedLevels: unlockedLevels,
    activeBadge: badge,
  );

  /// True when [candidate] is colored in, including the current level.
  bool isLevelReached(ProfileLevel candidate) {
    final current = level;
    if (current != null && candidate == current) return true;
    if (unlockedLevels case final unlocked?) {
      return unlocked.contains(candidate);
    }
    if (current == null) return false;
    return candidate.index <= current.index;
  }

  // TODO(DP-040): Confirm with product whether fill uses experience/next or
  // relative progress within the current level.
  double get fraction {
    if (level == ProfileLevel.ambassador) return 1;
    if (nextLevelTarget case final target?) {
      return (experience / target).clamp(0, 1).toDouble();
    }
    return 0;
  }

  /// Progress from the floor of the current level to the next one: what the
  /// gold stretch of the cultural path fills. Unlike [fraction], it starts
  /// empty right after levelling up.
  double get levelFraction {
    if (level == ProfileLevel.ambassador) return 1;
    final target = nextLevelTarget;
    if (target == null) return 0;
    final floor = currentLevelExperience ?? 0;
    if (target <= floor) return 0;
    return ((experience - floor) / (target - floor)).clamp(0, 1).toDouble();
  }

  int? get remainingExperience => switch (nextLevelTarget) {
    final target? => (target - experience).clamp(0, target),
    null => null,
  };
}

class UserProfile {
  UserProfile({
    required this.userId,
    required this.displayName,
    required this.progress,
    this.username,
    this.biography = '',
    this.municipality = '',
    this.avatarAsset,
    this.avatarUrl,
    this.planCount,
    this.friendCount = 0,
    this.organizerRating,
    Iterable<CompletedPlan> completedPlans = const [],
    Iterable<Activity> createdActivities = const [],
  }) : completedPlans = List.unmodifiable(completedPlans),
       createdActivities = List.unmodifiable(createdActivities);

  final String userId;
  final String displayName;
  final String? username;
  final String biography;
  final String municipality;
  final String? avatarAsset;
  final String? avatarUrl;
  final int? planCount;
  int get displayedPlanCount => planCount ?? completedPlans.length;
  final int friendCount;

  /// Feedback received as an organizer; not the user's ratings of attended plans.
  final double? organizerRating;
  final ProfileProgress progress;
  final List<CompletedPlan> completedPlans;
  final List<Activity> createdActivities;

  UserProfile withDetails({
    required String biography,
    required String municipality,
    String? name,
    String? username,
  }) {
    return UserProfile(
      userId: userId,
      displayName: name ?? displayName,
      username: username ?? this.username,
      biography: biography,
      municipality: municipality,
      avatarAsset: avatarAsset,
      avatarUrl: avatarUrl,
      planCount: planCount,
      friendCount: friendCount,
      organizerRating: organizerRating,
      progress: progress,
      completedPlans: completedPlans,
      createdActivities: createdActivities,
    );
  }

  UserProfile withProgress(ProfileProgress progress) => UserProfile(
    userId: userId,
    displayName: displayName,
    progress: progress,
    username: username,
    biography: biography,
    municipality: municipality,
    avatarAsset: avatarAsset,
    avatarUrl: avatarUrl,
    planCount: planCount,
    friendCount: friendCount,
    organizerRating: organizerRating,
    completedPlans: completedPlans,
    createdActivities: createdActivities,
  );

  /// [planCount] replaces the counter, e.g. with the plans just listed.
  UserProfile withCompletedPlans(
    Iterable<CompletedPlan> plans, {
    int? planCount,
  }) => UserProfile(
    userId: userId,
    displayName: displayName,
    progress: progress,
    username: username,
    biography: biography,
    municipality: municipality,
    avatarAsset: avatarAsset,
    avatarUrl: avatarUrl,
    planCount: planCount ?? this.planCount,
    friendCount: friendCount,
    organizerRating: organizerRating,
    completedPlans: plans,
    createdActivities: createdActivities,
  );

  UserProfile withCreatedActivities(Iterable<Activity> activities) =>
      UserProfile(
        userId: userId,
        displayName: displayName,
        progress: progress,
        username: username,
        biography: biography,
        municipality: municipality,
        avatarAsset: avatarAsset,
        avatarUrl: avatarUrl,
        planCount: planCount,
        friendCount: friendCount,
        organizerRating: organizerRating,
        completedPlans: completedPlans,
        createdActivities: activities,
      );
}
