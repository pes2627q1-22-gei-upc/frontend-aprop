import 'dart:convert';

import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/core/network/api_client.dart';
import 'package:aprop/features/profile/data/http_profile_repository.dart';
import 'package:aprop/features/profile/data/profile_json_mapper.dart';
import 'package:aprop/features/profile/models/profile_failure.dart';
import 'package:aprop/features/profile/models/user_profile.dart';
import 'package:aprop/features/profile/presentation/screens/profile_screen.dart';
import 'package:aprop/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'backend_profile_fixture.dart';
import 'fake_profile_repositories.dart';
import 'profile_test_data.dart';

http.Response _json(Object? body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json'},
);

Map<String, Object?> _profileWithBadge(Object? badge) => {
  ...backendProfile(withLevelProgress: true),
  'active-badge': badge,
};

void main() {
  group('contract (#217)', () {
    test('the chosen badge is read from the profile', () {
      final profile = profileFromJson(_profileWithBadge(2), profileUser);
      expect(profile.progress.activeBadge, ProfileLevel.explorer);
      expect(profile.progress.displayedBadge, ProfileLevel.explorer);
    });

    test('without a chosen badge the current level is shown', () {
      final profile = profileFromJson(_profileWithBadge(null), profileUser);
      expect(profile.progress.activeBadge, isNull);
      expect(profile.progress.displayedBadge, ProfileLevel.adventurer);
    });

    test('a malformed badge does not break the profile', () {
      for (final value in [0, 6, 'gold', 2.5]) {
        final profile = profileFromJson(_profileWithBadge(value), profileUser);
        expect(profile.progress.activeBadge, isNull, reason: '$value');
        expect(profile.progress.level, ProfileLevel.adventurer);
      }
    });

    test('a badge that is no longer unlocked falls back to the level', () {
      const progress = ProfileProgress(
        level: ProfileLevel.explorer,
        experience: 120,
        activeBadge: ProfileLevel.ambassador,
      );
      expect(progress.displayedBadge, ProfileLevel.explorer);
    });

    test('choosing a badge sends it with PATCH /users/me', () async {
      final bodies = <Object?>[];
      final repo = HttpProfileRepository(
        apiClient: ApiClient(
          idToken: () async => 'profile-token',
          client: MockClient((request) async {
            if (request.method == 'GET') {
              return _json(_profileWithBadge(null));
            }
            expect(request.method, 'PATCH');
            expect(request.url.path, '/users/me');
            final body = jsonDecode(request.body) as Map<String, Object?>;
            bodies.add(body);
            return _json(_profileWithBadge(body['active-badge']));
          }),
        ),
      );

      final chosen = await repo.setActiveBadge(
        user: profileUser,
        badge: ProfileLevel.explorer,
      );
      final cleared = await repo.setActiveBadge(user: profileUser, badge: null);

      expect(bodies, [
        {'active-badge': 2},
        {'active-badge': null},
      ]);
      expect(chosen.progress.displayedBadge, ProfileLevel.explorer);
      expect(cleared.progress.activeBadge, isNull);
    });

    test('a locked badge rejected by the server is reported as such', () {
      final repo = HttpProfileRepository(
        apiClient: ApiClient(
          idToken: () async => 'profile-token',
          client: MockClient(
            (request) async => request.method == 'GET'
                ? _json(_profileWithBadge(null))
                : _json({'error': 'level not unlocked'}, 403),
          ),
        ),
      );
      expect(
        repo.setActiveBadge(user: profileUser, badge: ProfileLevel.ambassador),
        throwsA(ProfileFailure.badgeLocked),
      );
    });
  });

  group('choosing the badge', () {
    late FakeProfileRepository profiles;
    late ProfileViewModel model;
    setUp(() async {
      profiles = FakeProfileRepository();
      model = ProfileViewModel(user: profileUser, repository: profiles);
      await model.load();
    });
    tearDown(() => model.dispose());

    test('a reached level is saved and shown', () async {
      expect(await model.selectBadge(ProfileLevel.curious), isTrue);
      expect(profiles.badges, [ProfileLevel.curious]);
      expect(model.profile!.progress.displayedBadge, ProfileLevel.curious);
      expect(model.badgeError, isNull);
    });

    test('a level not reached yet is not even sent', () async {
      expect(await model.selectBadge(ProfileLevel.ambassador), isFalse);
      expect(profiles.badges, isEmpty);
      expect(model.badgeError, isNotNull);
      expect(model.profile!.progress.displayedBadge, ProfileLevel.explorer);
    });

    test('a failed save keeps the previous badge and explains it', () async {
      profiles.onSetBadge = (_) async => throw Exception('offline');
      expect(await model.selectBadge(ProfileLevel.curious), isFalse);
      expect(model.badgeError, isNotNull);
      expect(model.isSaving, isFalse);
      expect(model.profile!.progress.displayedBadge, ProfileLevel.explorer);
    });

    testWidgets('«Decora» lists the badges and locks the higher levels', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: ProfileScreen(
            viewModel: model,
            onSettingsPressed: () {},
            onActivitySelected: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final title = find.byKey(const ValueKey('profile-badge-title'));
      expect(
        find.descendant(of: title, matching: find.text('Explorador/a')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('profile-decorate')));
      await tester.pumpAndSettle();

      final ambassador = find.byKey(const ValueKey('profile-badge-ambassador'));
      await tester.ensureVisible(ambassador);
      expect(
        tester
            .widget<ListTile>(
              find.descendant(of: ambassador, matching: find.byType(ListTile)),
            )
            .enabled,
        isFalse,
      );
      expect(
        find.descendant(
          of: ambassador,
          matching: find.textContaining("S'aconsegueix"),
        ),
        findsOneWidget,
      );
      await tester.tap(ambassador, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(profiles.badges, isEmpty);

      final curious = find.byKey(const ValueKey('profile-badge-curious'));
      await tester.ensureVisible(curious);
      await tester.tap(curious);
      await tester.pumpAndSettle();

      expect(profiles.badges, [ProfileLevel.curious]);
      expect(find.byKey(const ValueKey('profile-badge-curious')), findsNothing);
      expect(
        find.descendant(of: title, matching: find.text('Curiós/a')),
        findsOneWidget,
      );
    });
  });
}
