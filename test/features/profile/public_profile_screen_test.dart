import 'dart:async';

import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/features/activities/data/demo_activity_repository.dart';
import 'package:aprop/features/activities/models/activity.dart';
import 'package:aprop/features/profile/data/demo_public_profile_repository.dart';
import 'package:aprop/features/profile/models/public_profile.dart';
import 'package:aprop/features/profile/models/user_profile.dart';
import 'package:aprop/features/profile/presentation/screens/public_profile_screen.dart';
import 'package:aprop/features/profile/repositories/public_profile_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _ControlledPublicProfileRepository implements PublicProfileRepository {
  _ControlledPublicProfileRepository({this.plansVisible = true});

  bool plansVisible;
  Future<List<Activity>> Function(String userId)? onPastPlans;
  int pastPlansCalls = 0;

  final _activity = Activity(
    id: 'attended-1',
    title: 'Concert al parc',
    category: 'Música',
    municipality: 'Girona',
    startsAt: DateTime(2026, 10, 1),
    imageAsset: 'assets/images/jazz_al_parc.jpg',
    source: ActivitySource.community,
  );

  @override
  Future<PublicProfile> getPublicProfile(String userId) async => PublicProfile(
    profile: UserProfile(
      userId: userId,
      displayName: 'Laia Soler',
      username: 'laiasoler',
      progress: const ProfileProgress(level: null, experience: 0),
    ),
    isFriend: true,
    plansVisible: plansVisible,
  );

  @override
  Future<List<Activity>> getCreatedActivities(String userId) async => const [];

  @override
  Future<List<Activity>> getPastPlans(String userId) async {
    pastPlansCalls++;
    if (onPastPlans case final handler?) return handler(userId);
    return [_activity];
  }

  @override
  Future<FriendRequestResult> sendFriendRequest(String userId) async =>
      FriendRequestResult.alreadyFriends;
}

void main() {
  testWidgets(
    'The friend button and «Compartir perfil» fit 320 px with doubled text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: PublicProfileScreen(
            userId: 'demo-person-marc',
            repository: DemoPublicProfileRepository(
              activityRepository: DemoActivityRepository(),
            ),
            onActivitySelected: (_) {},
            onSharePressed: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final friend = find.byKey(const ValueKey('public-profile-friend'));
      await tester.ensureVisible(friend);
      await tester.tap(friend);
      await tester.pumpAndSettle();

      expect(find.text('Sol·licitud enviada'), findsOneWidget);
      expect(find.text('Compartir perfil'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Public profile Plans fets shows loading, error with retry and renders attended plans (#357)',
    (tester) async {
      final pending = Completer<List<Activity>>();
      final repo = _ControlledPublicProfileRepository(plansVisible: true)
        ..onPastPlans = (_) => pending.future;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: PublicProfileScreen(
            userId: 'other-user',
            repository: repo,
            onActivitySelected: (_) {},
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(
        find.text(currentL10n.publicProfileNoPlans('Laia Soler')),
        findsNothing,
      );

      pending.completeError(StateError('Offline'));
      await tester.pumpAndSettle();
      expect(
        find.text(currentL10n.publicProfilePlansLoadError),
        findsOneWidget,
      );
      expect(
        find.text(currentL10n.publicProfileNoPlans('Laia Soler')),
        findsNothing,
      );

      repo.onPastPlans = null;
      await tester.tap(find.text(currentL10n.retry));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('public-profile-activity-attended-1')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Public profile respects plans-visible privacy without requesting attended plans (#357)',
    (tester) async {
      final repo = _ControlledPublicProfileRepository(plansVisible: false);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: PublicProfileScreen(
            userId: 'other-user',
            repository: repo,
            onActivitySelected: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(currentL10n.profileTabCompletedPlans));
      await tester.pumpAndSettle();

      expect(repo.pastPlansCalls, 0);
      expect(
        find.text(currentL10n.publicProfilePlansHidden('Laia Soler')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
