const profileServerId = '11111111-1111-4111-8111-111111111111';
const otherProfileServerId = '22222222-2222-4222-8222-222222222222';

const levelBadgeNames = [
  'Curiós/a',
  'Explorador/a',
  'Aventurer/a cultural',
  'Descobridor/a cultural',
  'Ambaixador/a cultural',
];

const levelThresholds = [0, 100, 340, 500, 1000];

/// Contract #213. Defaults match 340 XP at level 3, next threshold 500.
Map<String, Object?> backendLevelProgress({
  int experience = 340,
  int level = 3,
  String? levelName,
  int currentLevelExperience = 340,
  int? nextLevelExperience = 500,
  bool atMaxLevel = false,
  List<Map<String, Object?>>? badges,
}) => {
  'experience': experience,
  'level': level,
  'level-name': levelName ?? levelBadgeNames[level - 1],
  'current-level-experience': currentLevelExperience,
  'next-level-experience': atMaxLevel ? null : nextLevelExperience,
  'badges':
      badges ??
      [
        for (var index = 0; index < levelBadgeNames.length; index++)
          {
            'level': index + 1,
            'name': levelBadgeNames[index],
            'required-experience': levelThresholds[index],
            'unlocked': index < level,
          },
      ],
};

Map<String, Object?> backendProfile({
  String account = 'user-a',
  bool withLevelProgress = false,
}) {
  final json = <String, Object?>{
    'id': profileServerId,
    'firebase-uid': account,
    'username': 'maria',
    'name': 'Maria Soler',
    'biography': 'Teatre i concerts',
    'profile-picture': 'https://images.example.test/avatar.png',
    'plans-count': 9,
    'completed-plans-count': 2,
    'friends-count': 3,
    'experience': 340,
    'level': 2,
    'rating': null,
    'reliability': 4.5,
    'show-plans': false,
  };
  if (withLevelProgress) json.addAll(backendLevelProgress());
  return json;
}
