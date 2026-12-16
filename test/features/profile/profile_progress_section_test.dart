import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/features/profile/models/user_profile.dart';
import 'package:aprop/features/profile/presentation/widgets/profile_level_arch.dart';
import 'package:aprop/features/profile/presentation/widgets/profile_progress_section.dart';
import 'package:aprop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('ca'));

  setUp(() => LocaleController.active = const Locale('ca'));

  Future<void> pumpProgress(
    WidgetTester tester,
    ProfileProgress progress, {
    double width = 390,
    double scale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ProfileProgressSection(progress: progress),
          ),
        ),
      ),
    );
  }

  ProfileLevelArchState archState(WidgetTester tester, ProfileLevel level) =>
      tester
          .widget<ProfileLevelArch>(
            find.descendant(
              of: find.byType(ProfileProgressSection),
              matching: find.byWidgetPredicate(
                (widget) => widget is ProfileLevelArch && widget.level == level,
              ),
            ),
          )
          .state;

  const reached = {
    ProfileLevel.curious,
    ProfileLevel.explorer,
    ProfileLevel.adventurer,
  };

  testWidgets(
    'The cultural path shows the five levels, where you are and the reward',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpProgress(
        tester,
        const ProfileProgress(
          level: ProfileLevel.adventurer,
          experience: 340,
          currentLevelExperience: 300,
          nextLevelTarget: 500,
          unlockedLevels: reached,
        ),
      );

      expect(find.text(l10n.profileCulturalPath), findsOneWidget);
      for (final label in [
        l10n.levelCurious,
        l10n.levelExplorer,
        l10n.levelAdventurer,
        l10n.levelDiscoverer,
        l10n.levelAmbassador,
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(
        archState(tester, ProfileLevel.curious),
        ProfileLevelArchState.reached,
      );
      expect(
        archState(tester, ProfileLevel.explorer),
        ProfileLevelArchState.reached,
      );
      expect(
        archState(tester, ProfileLevel.adventurer),
        ProfileLevelArchState.current,
      );
      expect(
        archState(tester, ProfileLevel.discoverer),
        ProfileLevelArchState.locked,
      );
      expect(
        archState(tester, ProfileLevel.ambassador),
        ProfileLevelArchState.locked,
      );
      // Reached levels carry a check; locked ones, a lock.
      expect(find.byIcon(Icons.check), findsNWidgets(2));
      expect(find.byIcon(Icons.lock_outline), findsNWidgets(2));

      expect(
        find.bySemanticsLabel(
          '${l10n.levelCurious}: ${l10n.levelStateReached}',
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          '${l10n.levelCultural(l10n.levelAdventurer)}: ${l10n.levelStateCurrent}',
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          '${l10n.levelCultural(l10n.levelAmbassador)}: ${l10n.levelStatePending}',
        ),
        findsOneWidget,
      );

      expect(find.text(l10n.xpOfTarget(340, 500)), findsOneWidget);
      expect(
        find.bySemanticsLabel(l10n.xpProgressOfSemantics(340, 500)),
        findsOneWidget,
      );
      expect(
        find.text(l10n.profileLevelNumbered('III', l10n.levelAdventurer)),
        findsOneWidget,
      );
      expect(find.text(l10n.profileYouAreHere.toUpperCase()), findsOneWidget);
      expect(
        find.text(
          l10n.xpRemainingForLevel(
            160,
            l10n.levelCultural(l10n.levelDiscoverer),
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.text(l10n.profileRewardShort(l10n.frameBlue)),
        findsOneWidget,
      );
      expect(find.byType(LinearProgressIndicator), findsNothing);
      semantics.dispose();
    },
  );

  group('The gold stretch fills the progress within the current level', () {
    test('from the floor of the level, not from 0 XP', () {
      // Explorer from 100 XP to 300: with 150 XP, a quarter of the way.
      const progress = ProfileProgress(
        level: ProfileLevel.explorer,
        experience: 150,
        currentLevelExperience: 100,
        nextLevelTarget: 300,
      );
      expect(progress.levelFraction, .25);
    });

    test('empty right after levelling up', () {
      const progress = ProfileProgress(
        level: ProfileLevel.adventurer,
        experience: 300,
        currentLevelExperience: 300,
        nextLevelTarget: 500,
      );
      expect(progress.levelFraction, 0);
    });

    test(
      'without a floor it counts from 0, and without a target it is empty',
      () {
        expect(
          const ProfileProgress(
            level: ProfileLevel.explorer,
            experience: 150,
            nextLevelTarget: 300,
          ).levelFraction,
          .5,
        );
        expect(
          const ProfileProgress(
            level: ProfileLevel.explorer,
            experience: 150,
          ).levelFraction,
          0,
        );
      },
    );

    test('full at the maximum level', () {
      expect(
        const ProfileProgress(
          level: ProfileLevel.ambassador,
          experience: 1200,
          currentLevelExperience: 1000,
        ).levelFraction,
        1,
      );
    });
  });

  testWidgets('The current level card is read as one announcement', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpProgress(
      tester,
      const ProfileProgress(
        level: ProfileLevel.explorer,
        experience: 150,
        currentLevelExperience: 100,
        nextLevelTarget: 300,
        unlockedLevels: {ProfileLevel.curious, ProfileLevel.explorer},
      ),
    );
    final node = tester.getSemantics(
      find.text(l10n.profileYouAreHere.toUpperCase()),
    );
    expect(node.label, contains(l10n.profileYouAreHere));
    expect(
      node.label,
      contains(l10n.profileLevelNumbered('II', l10n.levelExplorer)),
    );
    semantics.dispose();
  });

  testWidgets('An explicitly locked lower level stays locked', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpProgress(
      tester,
      const ProfileProgress(
        level: ProfileLevel.adventurer,
        experience: 340,
        nextLevelTarget: 500,
        unlockedLevels: {ProfileLevel.curious, ProfileLevel.adventurer},
      ),
    );

    expect(
      archState(tester, ProfileLevel.explorer),
      ProfileLevelArchState.locked,
    );
    expect(
      find.bySemanticsLabel('${l10n.levelExplorer}: ${l10n.levelStatePending}'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.lock_outline), findsNWidgets(3));
    semantics.dispose();
  });

  testWidgets('The current level stays reached even when omitted from unlocked', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpProgress(
      tester,
      const ProfileProgress(
        level: ProfileLevel.adventurer,
        experience: 340,
        nextLevelTarget: 500,
        unlockedLevels: {ProfileLevel.curious, ProfileLevel.explorer},
      ),
    );

    expect(
      archState(tester, ProfileLevel.adventurer),
      ProfileLevelArchState.current,
    );
    expect(find.byIcon(Icons.lock_outline), findsNWidgets(2));
    expect(
      find.bySemanticsLabel(
        '${l10n.levelCultural(l10n.levelAdventurer)}: ${l10n.levelStateCurrent}',
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('The maximum level hides the target even if one is supplied', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpProgress(
      tester,
      const ProfileProgress(
        level: ProfileLevel.ambassador,
        experience: 1200,
        currentLevelExperience: 1000,
        nextLevelTarget: 2000,
        unlockedLevels: {
          ProfileLevel.curious,
          ProfileLevel.explorer,
          ProfileLevel.adventurer,
          ProfileLevel.discoverer,
          ProfileLevel.ambassador,
        },
      ),
    );

    expect(find.byIcon(Icons.lock_outline), findsNothing);
    expect(
      archState(tester, ProfileLevel.ambassador),
      ProfileLevelArchState.current,
    );
    expect(find.text(l10n.xpValue(1200)), findsOneWidget);
    expect(find.text(l10n.xpMaxLevel), findsOneWidget);
    expect(find.textContaining(' / '), findsNothing);
    expect(
      find.bySemanticsLabel(l10n.xpProgressSemantics(1200)),
      findsOneWidget,
    );
    expect(find.text(l10n.profileRewardShort(l10n.frameGold)), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('With 0 XP the first level is where you are', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpProgress(
      tester,
      const ProfileProgress(
        level: ProfileLevel.curious,
        experience: 0,
        currentLevelExperience: 0,
        nextLevelTarget: 100,
        unlockedLevels: {ProfileLevel.curious},
      ),
    );

    expect(
      find.bySemanticsLabel('${l10n.levelCurious}: ${l10n.levelStateCurrent}'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.lock_outline), findsNWidgets(4));
    expect(find.byIcon(Icons.check), findsNothing);
    expect(find.text(l10n.xpOfTarget(0, 100)), findsOneWidget);
    expect(
      find.text(l10n.profileLevelNumbered('I', l10n.levelCurious)),
      findsOneWidget,
    );
    expect(
      find.text(l10n.xpRemainingForLevel(100, l10n.levelExplorer)),
      findsOneWidget,
    );
    expect(find.text(l10n.profileRewardShort(l10n.frameGreen)), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('The path fits 320 px with doubled text', (tester) async {
    await pumpProgress(
      tester,
      const ProfileProgress(
        level: ProfileLevel.explorer,
        experience: 150,
        nextLevelTarget: 300,
        unlockedLevels: {ProfileLevel.curious, ProfileLevel.explorer},
      ),
      width: 320,
      scale: 2,
    );
    expect(tester.takeException(), isNull);
    expect(find.text(l10n.profileYouAreHere.toUpperCase()), findsOneWidget);
  });

  testWidgets('Without a level, only the XP total is shown', (tester) async {
    await pumpProgress(
      tester,
      const ProfileProgress(level: null, experience: 340),
    );

    expect(find.text(l10n.xpValue(340)), findsOneWidget);
    expect(find.text(l10n.profileCulturalPath), findsNothing);
    expect(find.byType(ProfileLevelArch), findsNothing);
    expect(find.byIcon(Icons.lock_outline), findsNothing);
  });
}
