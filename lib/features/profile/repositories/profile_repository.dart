import '../../auth/models/app_user.dart';
import '../models/user_profile.dart';
import '../models/profile_capabilities.dart';
import '../models/profile_avatar.dart';
import '../../activities/models/activity.dart';

abstract interface class ProfileRepository {
  ProfileCapabilities get capabilities;

  /// Returns the signed-in account's metadata; completed plans and created
  /// activities load separately.
  /// Throws on a data-access failure; no other account may be substituted.
  Future<UserProfile> getProfile(AppUser user);

  /// A separate failure must not turn a failed collection into an empty one.
  Future<List<CompletedPlan>> getCompletedPlans(AppUser user);

  /// A separate failure must not turn a failed collection into an empty one.
  Future<List<Activity>> getCreatedActivities(AppUser user);

  /// Confirms supported edits or throws without claiming success.
  /// Optional identity fields are available only with editIdentity capability.
  Future<UserProfile> updateDetails({
    required AppUser user,
    required String biography,
    required String municipality,
    String? name,
    String? username,
  });

  Future<UserProfile> uploadAvatar({
    required AppUser user,
    required ProfileAvatar avatar,
  });

  /// Chooses the level badge shown on the profile (#67); null goes back to
  /// the badge of the current level. Throws [ProfileFailure.badgeLocked] for
  /// a level not reached yet.
  Future<UserProfile> setActiveBadge({
    required AppUser user,
    required ProfileLevel? badge,
  });
}
