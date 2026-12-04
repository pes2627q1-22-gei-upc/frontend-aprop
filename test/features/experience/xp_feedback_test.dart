import 'dart:async';

import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/features/activities/models/activity.dart';
import 'package:aprop/features/auth/models/app_user.dart';
import 'package:aprop/features/experience/models/xp_gain.dart';
import 'package:aprop/features/experience/presentation/xp_feedback_listener.dart';
import 'package:aprop/features/experience/xp_feedback.dart';
import 'package:aprop/features/profile/models/profile_avatar.dart';
import 'package:aprop/features/profile/models/profile_capabilities.dart';
import 'package:aprop/features/profile/models/user_profile.dart';
import 'package:aprop/features/profile/repositories/profile_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _user = AppUser(
  id: 'user-a',
  email: 'ada@example.test',
  firstName: 'Ada',
  lastName: 'Sol',
  emailVerified: true,
  username: 'ada',
);

const _otherUser = AppUser(
  id: 'user-b',
  email: 'biel@example.test',
  firstName: 'Biel',
  lastName: 'Roca',
  emailVerified: true,
  username: 'biel',
);

ProfileProgress _progress({required int experience, required int level}) =>
    ProfileProgress(
      level: ProfileLevel.values[level - 1],
      experience: experience,
      serverLevel: level,
    );

UserProfile _profile(ProfileProgress progress, {AppUser user = _user}) =>
    UserProfile(
      userId: user.id,
      displayName: user.fullName,
      progress: progress,
    );

class _Profiles implements ProfileRepository {
  _Profiles(this.progress);

  ProfileProgress progress;
  Object? error;
  int reads = 0;
  final List<Completer<UserProfile>> pendingReads = [];

  @override
  ProfileCapabilities get capabilities => ProfileCapabilities.demo;

  @override
  Future<UserProfile> getProfile(AppUser user) async {
    reads++;
    if (pendingReads.isNotEmpty) {
      return pendingReads.removeAt(0).future;
    }
    final failure = error;
    if (failure != null) throw failure;
    return _profile(progress, user: user);
  }

  @override
  Future<List<Activity>> getCreatedActivities(AppUser user) async =>
      const <Activity>[];

  @override
  Future<UserProfile> updateDetails({
    required AppUser user,
    required String biography,
    required String municipality,
    String? name,
    String? username,
  }) async => _profile(progress);

  @override
  Future<UserProfile> uploadAvatar({
    required AppUser user,
    required ProfileAvatar avatar,
  }) async => _profile(progress);
}

void main() {
  setUp(() => LocaleController.active = const Locale('ca'));

  test('computes the XP delta when the level stays the same', () {
    final gain = xpGainBetween(
      _progress(experience: 40, level: 1),
      _progress(experience: 50, level: 1),
    );

    expect(gain?.points, 10);
    expect(gain?.leveledUp, isFalse);
  });

  test('detects a level-up and keeps the new level', () {
    final gain = xpGainBetween(
      _progress(experience: 90, level: 1),
      _progress(experience: 110, level: 2),
    );

    expect(gain?.points, 20);
    expect(gain?.newLevel, ProfileLevel.explorer);
  });

  test('gives no gain when experience does not increase', () {
    final same = _progress(experience: 40, level: 1);

    expect(xpGainBetween(same, same), isNull);
    expect(xpGainBetween(same, _progress(experience: 40, level: 1)), isNull);
    expect(
      xpGainBetween(
        _progress(experience: 50, level: 1),
        _progress(experience: 40, level: 1),
      ),
      isNull,
    );
  });

  test('publishes a gain after a successful refresh', () async {
    final profiles = _Profiles(_progress(experience: 40, level: 1));
    final feedback = XpFeedback(profiles: profiles);
    await feedback.ensureBaseline(_user);

    profiles.progress = _progress(experience: 55, level: 1);
    await feedback.afterAction(_user);

    expect(feedback.pending?.points, 15);
    expect(feedback.pending?.leveledUp, isFalse);
    expect(feedback.revision, 1);
  });

  test('stays quiet when the refreshed total is unchanged', () async {
    final profiles = _Profiles(_progress(experience: 40, level: 1));
    final feedback = XpFeedback(profiles: profiles);
    await feedback.ensureBaseline(_user);

    await feedback.afterAction(_user);

    expect(feedback.pending, isNull);
    expect(feedback.revision, 0);
    expect(profiles.reads, 2);
  });

  test(
    'a failed refresh does not report a gain or drop the baseline',
    () async {
      final profiles = _Profiles(_progress(experience: 40, level: 1));
      final feedback = XpFeedback(profiles: profiles);
      await feedback.ensureBaseline(_user);
      profiles.error = StateError('offline');

      await feedback.afterAction(_user);

      expect(feedback.pending, isNull);
      expect(feedback.revision, 0);

      profiles.error = null;
      profiles.progress = _progress(experience: 110, level: 2);
      await feedback.afterAction(_user);

      expect(feedback.pending?.points, 70);
      expect(feedback.pending?.newLevel, ProfileLevel.explorer);
    },
  );

  test(
    'without a baseline, the first action establishes it and shows nothing',
    () async {
      final profiles = _Profiles(_progress(experience: 50, level: 1));
      final feedback = XpFeedback(profiles: profiles);

      await feedback.afterAction(_user);

      expect(feedback.pending, isNull);
      expect(feedback.revision, 0);

      profiles.progress = _progress(experience: 75, level: 1);
      await feedback.afterAction(_user);

      expect(feedback.pending?.points, 25);
      expect(feedback.revision, 1);
    },
  );

  test('two concurrent afterAction calls publish one combined gain', () async {
    final profiles = _Profiles(_progress(experience: 40, level: 1));
    final feedback = XpFeedback(profiles: profiles);
    await feedback.ensureBaseline(_user);

    final firstRead = Completer<UserProfile>();
    profiles.pendingReads.add(firstRead);
    profiles.progress = _progress(experience: 70, level: 1);

    var notifications = 0;
    feedback.addListener(() => notifications++);

    final first = feedback.afterAction(_user);
    final second = feedback.afterAction(_user);
    firstRead.complete(_profile(_progress(experience: 70, level: 1)));
    await Future.wait([first, second]);

    expect(notifications, 1);
    expect(feedback.pending?.points, 30);
    expect(feedback.revision, 1);
  });

  test('bindAccount to another user drops an in-flight stale gain', () async {
    final profiles = _Profiles(_progress(experience: 40, level: 1));
    final feedback = XpFeedback(profiles: profiles);
    await feedback.ensureBaseline(_user);

    final inflight = Completer<UserProfile>();
    profiles.pendingReads.add(inflight);

    final run = feedback.afterAction(_user);
    await Future<void>.delayed(Duration.zero);
    feedback.bindAccount(_otherUser.id);
    inflight.complete(_profile(_progress(experience: 60, level: 1)));
    await run;

    expect(feedback.pending, isNull);
    expect(feedback.revision, 0);
  });

  test(
    're-binding the same user invalidates an in-flight read via epoch',
    () async {
      final profiles = _Profiles(_progress(experience: 40, level: 1));
      final feedback = XpFeedback(profiles: profiles);
      await feedback.ensureBaseline(_user);

      final inflight = Completer<UserProfile>();
      profiles.pendingReads.add(inflight);

      final run = feedback.afterAction(_user);
      await Future<void>.delayed(Duration.zero);
      feedback.bindAccount(_otherUser.id);
      feedback.bindAccount(_user.id);
      inflight.complete(_profile(_progress(experience: 60, level: 1)));
      await run;

      expect(feedback.pending, isNull);
      expect(feedback.revision, 0);
    },
  );

  test('remember ignores a lower total', () async {
    final profiles = _Profiles(_progress(experience: 40, level: 1));
    final feedback = XpFeedback(profiles: profiles);
    await feedback.ensureBaseline(_user);

    feedback.remember(_profile(_progress(experience: 20, level: 1)));

    profiles.progress = _progress(experience: 50, level: 1);
    await feedback.afterAction(_user);

    expect(feedback.pending?.points, 10);
  });

  test(
    'dispose ignores in-flight and later updates without notifying',
    () async {
      final profiles = _Profiles(_progress(experience: 40, level: 1));
      final feedback = XpFeedback(profiles: profiles);
      await feedback.ensureBaseline(_user);

      final inflight = Completer<UserProfile>();
      profiles.pendingReads.add(inflight);

      final run = feedback.afterAction(_user);
      await Future<void>.delayed(Duration.zero);
      feedback.dispose();
      inflight.complete(_profile(_progress(experience: 60, level: 1)));
      await run;

      feedback.bindAccount(_otherUser.id);
      await feedback.afterAction(_user);

      expect(feedback.pending, isNull);
      expect(feedback.revision, 0);
    },
  );

  testWidgets('shows +N XP, and the new level when it changed', (tester) async {
    final profiles = _Profiles(_progress(experience: 90, level: 1));
    final feedback = XpFeedback(profiles: profiles);
    await feedback.ensureBaseline(_user);
    await tester.pumpWidget(
      MaterialApp(
        home: XpFeedbackListener(
          feedback: feedback,
          child: const Scaffold(body: SizedBox.shrink()),
        ),
      ),
    );

    profiles.progress = _progress(experience: 100, level: 1);
    await feedback.afterAction(_user);
    await tester.pumpAndSettle();

    expect(find.text('+10 XP'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    profiles.progress = _progress(experience: 120, level: 2);
    await feedback.afterAction(_user);
    await tester.pumpAndSettle();

    expect(
      find.text('+20 XP. Has pujat al nivell Explorador/a'),
      findsOneWidget,
    );
  });

  testWidgets(
    'queues the XP snackbar after an existing snackbar so both appear',
    (tester) async {
      final profiles = _Profiles(_progress(experience: 40, level: 1));
      final feedback = XpFeedback(profiles: profiles);
      await feedback.ensureBaseline(_user);
      late BuildContext scaffoldContext;

      await tester.pumpWidget(
        MaterialApp(
          home: XpFeedbackListener(
            feedback: feedback,
            child: Scaffold(
              body: Builder(
                builder: (context) {
                  scaffoldContext = context;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      );

      ScaffoldMessenger.of(scaffoldContext)
          .showSnackBar(const SnackBar(content: Text('Gràcies!')));
      await tester.pumpAndSettle();
      expect(find.text('Gràcies!'), findsOneWidget);

      profiles.progress = _progress(experience: 55, level: 1);
      await feedback.afterAction(_user);
      await tester.pump();

      expect(find.text('Gràcies!'), findsOneWidget);
      expect(find.text('+15 XP'), findsNothing);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      expect(find.text('+15 XP'), findsOneWidget);
    },
  );
}
