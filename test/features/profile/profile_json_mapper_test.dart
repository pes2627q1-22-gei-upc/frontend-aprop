import 'package:aprop/features/profile/data/profile_json_mapper.dart';
import 'package:aprop/features/profile/models/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

import 'backend_profile_fixture.dart';
import 'profile_test_data.dart';

void main() {
  UserProfile map(Map<String, Object?> json) =>
      profileFromJson(json, profileUser);

  test(
    'Maps the level contract into badges, the floor and the next target',
    () {
      final progress = map({...backendProfile(), ...backendLevelProgress()})
          .progress;

      expect(progress.level, ProfileLevel.adventurer);
      expect(progress.experience, 340);
      expect(progress.serverLevel, 3);
      expect(progress.currentLevelExperience, 340);
      expect(progress.nextLevelTarget, 500);
      expect(progress.fraction, .68);
      expect(progress.isLevelReached(ProfileLevel.curious), isTrue);
      expect(progress.isLevelReached(ProfileLevel.explorer), isTrue);
      expect(progress.isLevelReached(ProfileLevel.adventurer), isTrue);
      expect(progress.isLevelReached(ProfileLevel.discoverer), isFalse);
      expect(progress.isLevelReached(ProfileLevel.ambassador), isFalse);
    },
  );

  test('A locked badge stays locked even when its index is below the current level', () {
    final progress = map({
      ...backendProfile(),
      ...backendLevelProgress(
        badges: [
          for (var index = 0; index < levelBadgeNames.length; index++)
            {
              'level': index + 1,
              'name': levelBadgeNames[index],
              'required-experience': levelThresholds[index],
              'unlocked': index == 0 || index == 2,
            },
        ],
      ),
    }).progress;

    expect(progress.level, ProfileLevel.adventurer);
    expect(progress.isLevelReached(ProfileLevel.explorer), isFalse);
    expect(progress.isLevelReached(ProfileLevel.adventurer), isTrue);
  });

  test('0 XP is level 1 with only the first badge unlocked', () {
    final progress = map({
      ...backendProfile(),
      ...backendLevelProgress(
        experience: 0,
        level: 1,
        currentLevelExperience: 0,
        nextLevelExperience: 100,
      ),
    }).progress;

    expect(progress.level, ProfileLevel.curious);
    expect(progress.experience, 0);
    expect(progress.currentLevelExperience, 0);
    expect(progress.nextLevelTarget, 100);
    expect(progress.fraction, 0);
    expect(progress.isLevelReached(ProfileLevel.curious), isTrue);
    expect(progress.isLevelReached(ProfileLevel.explorer), isFalse);
  });

  test('The maximum level has a null next threshold and a full bar', () {
    final progress = map({
      ...backendProfile(),
      ...backendLevelProgress(
        experience: 1200,
        level: 5,
        currentLevelExperience: 1000,
        atMaxLevel: true,
      ),
    }).progress;

    expect(progress.level, ProfileLevel.ambassador);
    expect(progress.nextLevelTarget, isNull);
    expect(progress.currentLevelExperience, 1000);
    expect(progress.fraction, 1);
    expect(progress.isLevelReached(ProfileLevel.ambassador), isTrue);
    expect(progress.remainingExperience, isNull);
  });

  test('The numeric level wins over a conflicting level name', () {
    final progress = map({
      ...backendProfile(),
      ...backendLevelProgress(level: 4),
      'level-name': 'Curiós/a',
    }).progress;

    expect(progress.level, ProfileLevel.discoverer);
  });

  test('A missing numeric level falls back to the level name', () {
    final progress = map(
      {...backendProfile(), ...backendLevelProgress()}..remove('level'),
    ).progress;

    expect(progress.serverLevel, isNull);
    expect(progress.level, ProfileLevel.adventurer);
  });

  test('Missing level fields keep the previous XP-only progress', () {
    final progress = map(backendProfile()).progress;

    expect(progress.level, isNull);
    expect(progress.experience, 340);
    expect(progress.serverLevel, 2);
    expect(progress.nextLevelTarget, isNull);
    expect(progress.unlockedLevels, isNull);
    expect(progress.isLevelReached(ProfileLevel.explorer), isFalse);
  });

  test(
    'Current level counts as reached even when its badge is marked locked',
    () {
      final progress = map({
        ...backendProfile(),
        ...backendLevelProgress(
          level: 3,
          badges: [
            for (var index = 0; index < levelBadgeNames.length; index++)
              {
                'level': index + 1,
                'name': levelBadgeNames[index],
                'required-experience': levelThresholds[index],
                'unlocked': index < 2,
              },
          ],
        ),
      }).progress;

      expect(progress.level, ProfileLevel.adventurer);
      expect(progress.isLevelReached(ProfileLevel.curious), isTrue);
      expect(progress.isLevelReached(ProfileLevel.explorer), isTrue);
      expect(progress.isLevelReached(ProfileLevel.adventurer), isTrue);
      expect(progress.isLevelReached(ProfileLevel.discoverer), isFalse);
      expect(progress.isLevelReached(ProfileLevel.ambassador), isFalse);
    },
  );

  test('Out-of-range level (0 or 6) with level-name falls back to XP-only progress', () {
    for (final badLevel in [0, 6]) {
      final profile = map({
        ...backendProfile(),
        ...backendLevelProgress(),
        'level': badLevel,
        'level-name': 'Aventurer/a cultural',
      });

      expect(profile.username, 'maria');
      expect(profile.progress.level, isNull);
      expect(profile.progress.experience, 340);
      expect(profile.progress.nextLevelTarget, isNull);
      expect(profile.progress.currentLevelExperience, isNull);
      expect(profile.progress.unlockedLevels, isNull);
    }
  });

  test('Unused badge fields with unexpected types do not break parsing', () {
    final progress = map({
      ...backendProfile(),
      ...backendLevelProgress(
        badges: [
          {
            'level': 1,
            'name': 42,
            'required-experience': 'bad',
            'unlocked': true,
          },
          {
            'level': 2,
            'name': null,
            'required-experience': -10,
            'unlocked': true,
          },
          {'level': 3, 'unlocked': true},
        ],
      ),
    }).progress;

    expect(progress.level, ProfileLevel.adventurer);
    expect(progress.isLevelReached(ProfileLevel.curious), isTrue);
    expect(progress.isLevelReached(ProfileLevel.explorer), isTrue);
    expect(progress.isLevelReached(ProfileLevel.adventurer), isTrue);
    expect(progress.isLevelReached(ProfileLevel.discoverer), isFalse);
  });

  test(
    'Malformed gamification fields fall back to XP-only instead of throwing',
    () {
      for (final extra in [
        {'badges': 'nope'},
        {
          'badges': ['not-a-map'],
        },
        {
          'badges': [
            {'level': 1, 'unlocked': 'yes'},
          ],
        },
        {
          'badges': [
            {'level': 1, 'unlocked': true},
            {'level': 1, 'unlocked': false},
          ],
        },
        {
          'badges': [
            {'level': 0, 'unlocked': true},
          ],
        },
        {
          'badges': [
            {'level': 6, 'unlocked': true},
          ],
        },
        {'next-level-experience': 0},
        {'next-level-experience': -5},
        {'current-level-experience': -1},
        {'level-name': 3},
        {'level': 0},
        {'level': 'three'},
      ]) {
        final profile = map({...backendProfile(), ...extra});
        expect(profile.username, 'maria');
        expect(profile.progress.level, isNull);
        expect(profile.progress.experience, 340);
        expect(profile.progress.nextLevelTarget, isNull);
        expect(profile.progress.currentLevelExperience, isNull);
        expect(profile.progress.unlockedLevels, isNull);
      }
    },
  );
}
