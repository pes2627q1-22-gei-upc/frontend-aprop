import '../../auth/models/app_user.dart';
import '../models/user_profile.dart';

UserProfile profileFromJson(Map<String, Object?> json, AppUser account) =>
    userProfileFromJson(json, userId: account.id);

/// Same mapping for any person; [userId] is the ID the profile is kept under.
UserProfile userProfileFromJson(
  Map<String, Object?> json, {
  required String userId,
}) {
  String text(String field) {
    if (json[field] case final String value) return value.trim();
    throw FormatException('Expected profile $field');
  }

  int count(String field) {
    if (json[field] case final int value when value >= 0) return value;
    throw FormatException('Expected non-negative $field');
  }

  final username = text('username');
  if (username.isEmpty) throw const FormatException('Expected a username');
  final rawName = text('name');
  final picture = text('profile-picture');
  final uri = Uri.tryParse(picture);
  final avatarUrl =
      uri != null &&
          {'http', 'https'}.contains(uri.scheme) &&
          uri.host.isNotEmpty &&
          uri.userInfo.isEmpty
      ? uri.toString()
      : null;
  final rawRating = json['reliability'] ?? json['rating'];
  if (rawRating != null &&
      (rawRating is! num ||
          !rawRating.isFinite ||
          rawRating < 0 ||
          rawRating > 5)) {
    throw const FormatException('Invalid organizer rating');
  }
  return UserProfile(
    userId: userId,
    displayName: rawName.isEmpty ? username : rawName,
    username: username,
    biography: text('biography'),
    avatarUrl: avatarUrl,
    // «Plans» counts the ones already over, not every sign-up (Issue #372).
    // Older payloads without the field fall back to all the sign-ups.
    planCount: json.containsKey('completed-plans-count')
        ? count('completed-plans-count')
        : count('plans-count'),
    friendCount: count('friends-count'),
    organizerRating: rawRating is num && rawRating > 0
        ? rawRating.toDouble()
        : null,
    progress: _progressFromJson(
      json,
      experience: count('experience'),
      rawLevel: json['level'],
    ),
  );
}

// Fallback only: the backend always sends the numeric `level` (contract #213),
// which takes precedence; names cover older or partial payloads.
const _levelNames = <String, ProfileLevel>{
  'curiós/a': ProfileLevel.curious,
  'curios/a': ProfileLevel.curious,
  'explorador/a': ProfileLevel.explorer,
  'aventurer/a': ProfileLevel.adventurer,
  'aventurer/a cultural': ProfileLevel.adventurer,
  'descobridor/a': ProfileLevel.discoverer,
  'descobridor/a cultural': ProfileLevel.discoverer,
  'ambaixador/a': ProfileLevel.ambassador,
  'ambaixador/a cultural': ProfileLevel.ambassador,
};

/// Maps the #213 level contract. Responses that omit or send malformed
/// gamification metadata fall back to XP-only progress so `GET /users/me`
/// parsing never fails on gamification fields.
ProfileProgress _progressFromJson(
  Map<String, Object?> json, {
  required int experience,
  required Object? rawLevel,
}) {
  final serverLevel = rawLevel is int && rawLevel >= 1 ? rawLevel : null;
  final xpOnly = ProfileProgress(
    level: null,
    experience: experience,
    serverLevel: serverLevel,
  );
  final hasLevelContract =
      json.containsKey('badges') ||
      json.containsKey('level-name') ||
      json.containsKey('current-level-experience') ||
      json.containsKey('next-level-experience');
  if (!hasLevelContract) {
    // TODO(DP-040): No level metadata yet. Do not invent the five badges.
    return xpOnly;
  }

  ProfileLevel? numericLevel;
  if (rawLevel != null) {
    numericLevel = rawLevel is int ? _profileLevel(rawLevel) : null;
    if (numericLevel == null) return xpOnly;
  }

  final (levelNameValid, levelName) = _optionalText(json, 'level-name');
  if (!levelNameValid) return xpOnly;

  final (unlockedValid, unlocked) = _unlockedLevels(json);
  if (!unlockedValid) return xpOnly;

  final (nextValid, nextLevelTarget) = _nextLevelTarget(json);
  if (!nextValid) return xpOnly;

  final (currentValid, currentLevelExperience) = _currentLevelExperience(json);
  if (!currentValid) return xpOnly;

  final level =
      numericLevel ??
      profileLevelFromName(levelName) ??
      _highestUnlocked(unlocked);
  if (level == null) return xpOnly;

  return ProfileProgress(
    level: level,
    experience: experience,
    nextLevelTarget: nextLevelTarget,
    serverLevel: serverLevel,
    currentLevelExperience: currentLevelExperience,
    unlockedLevels: unlocked,
    activeBadge: _activeBadge(json['active-badge']),
  );
}

/// `active-badge` (#217): 1..5 or null. Anything else is ignored rather than
/// failing the whole profile, and the current level is shown instead.
ProfileLevel? _activeBadge(Object? value) =>
    value is int ? _profileLevel(value) : null;

ProfileLevel? _profileLevel(int? level) {
  if (level == null || level < 1 || level > ProfileLevel.values.length) {
    return null;
  }
  return ProfileLevel.values[level - 1];
}

/// Level whose backend name is [name] («Explorador/a»), or null if unknown.
ProfileLevel? profileLevelFromName(String? name) {
  if (name == null) return null;
  return _levelNames[name.toLowerCase()];
}

ProfileLevel? _highestUnlocked(Set<ProfileLevel>? unlocked) {
  if (unlocked == null || unlocked.isEmpty) return null;
  return unlocked.reduce(
    (best, level) => level.index > best.index ? level : best,
  );
}

(bool, String?) _optionalText(Map<String, Object?> json, String field) {
  if (!json.containsKey(field)) return (true, null);
  final value = json[field];
  if (value == null) return (true, null);
  if (value is! String) return (false, null);
  final trimmed = value.trim();
  return (true, trimmed.isEmpty ? null : trimmed);
}

(bool, int?) _currentLevelExperience(Map<String, Object?> json) {
  if (!json.containsKey('current-level-experience')) return (true, null);
  final value = json['current-level-experience'];
  if (value == null) return (true, null);
  if (value is! int || value < 0) return (false, null);
  return (true, value);
}

/// Null means either the field is absent or the user is at the maximum level.
(bool, int?) _nextLevelTarget(Map<String, Object?> json) {
  if (!json.containsKey('next-level-experience')) return (true, null);
  final value = json['next-level-experience'];
  if (value == null) return (true, null);
  if (value is! int || value <= 0) return (false, null);
  return (true, value);
}

(bool, Set<ProfileLevel>?) _unlockedLevels(Map<String, Object?> json) {
  if (!json.containsKey('badges')) return (true, null);
  final raw = json['badges'];
  if (raw is! List) return (false, null);
  final unlocked = <ProfileLevel>{};
  final seen = <int>{};
  for (final item in raw) {
    if (item is! Map) return (false, null);
    final level = item['level'];
    if (level is! int || level < 1 || level > ProfileLevel.values.length) {
      return (false, null);
    }
    if (!seen.add(level)) return (false, null);
    final isUnlocked = item['unlocked'];
    if (isUnlocked is! bool) return (false, null);
    if (isUnlocked) unlocked.add(ProfileLevel.values[level - 1]);
  }
  return (true, unlocked);
}
