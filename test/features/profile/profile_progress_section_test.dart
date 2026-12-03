import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/features/profile/models/user_profile.dart';
import 'package:aprop/features/profile/presentation/widgets/profile_palette.dart';
import 'package:aprop/features/profile/presentation/widgets/profile_progress_section.dart';
import 'package:aprop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('ca'));
  final palette = AppTheme.light.extension<ProfilePalette>()!;

  setUp(() => LocaleController.active = const Locale('ca'));

  Future<void> pumpProgress(
    WidgetTester tester,
    ProfileProgress progress,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: ProfileProgressSection(progress: progress)),
      ),
    );
  }

  BoxDecoration badgeDecoration(WidgetTester tester, String label) {
    final column = find
        .ancestor(of: find.text(label), matching: find.byType(Column))
        .first;
    final container = find.descendant(
      of: column,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration! as BoxDecoration).shape == BoxShape.circle &&
            (widget.decoration! as BoxDecoration).border != null,
      ),
    );
    return tester.widget<Container>(container).decoration! as BoxDecoration;
  }

  const reached = {
    ProfileLevel.curious,
    ProfileLevel.explorer,
    ProfileLevel.adventurer,
  };

  testWidgets('Shows five badges, the current outline and the XP fraction', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    const progress = ProfileProgress(
      level: ProfileLevel.adventurer,
      experience: 340,
      currentLevelExperience: 340,
      nextLevelTarget: 500,
      unlockedLevels: reached,
    );
    await pumpProgress(tester, progress);

    expect(find.text(l10n.levelCurious), findsOneWidget);
    expect(find.text(l10n.levelExplorer), findsOneWidget);
    expect(find.text(l10n.levelAdventurer), findsOneWidget);
    expect(find.text(l10n.levelDiscoverer), findsOneWidget);
    expect(find.text(l10n.levelAmbassador), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        '${l10n.levelCultural(l10n.levelCurious)}: ${l10n.levelStateReached}',
      ),
      findsNothing,
    );
    expect(
      find.bySemanticsLabel('${l10n.levelCurious}: ${l10n.levelStateReached}'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('${l10n.levelExplorer}: ${l10n.levelStateReached}'),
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
        '${l10n.levelCultural(l10n.levelDiscoverer)}: ${l10n.levelStatePending}',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        '${l10n.levelCultural(l10n.levelAmbassador)}: ${l10n.levelStatePending}',
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.lock_outline), findsNWidgets(2));
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    expect(find.byIcon(Icons.hiking), findsOneWidget);

    expect(
      badgeDecoration(tester, l10n.levelAdventurer).border!.top.color,
      AppTheme.forest,
    );
    expect(
      badgeDecoration(tester, l10n.levelExplorer).border!.top.color,
      palette.gold,
    );
    expect(
      badgeDecoration(tester, l10n.levelDiscoverer).border!.top.color,
      palette.lockedBackground,
    );

    expect(find.text(l10n.xpOfTarget(340, 500)), findsOneWidget);
    expect(
      find.text(
        l10n.xpRemainingForLevel(160, l10n.levelCultural(l10n.levelDiscoverer)),
      ),
      findsOneWidget,
    );
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, progress.fraction);
    expect(bar.value, closeTo(340 / 500, 0.0001));
    expect(
      find.bySemanticsLabel(l10n.xpProgressOfSemantics(340, 500)),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('An explicitly locked lower badge stays locked', (tester) async {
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
      find.bySemanticsLabel('${l10n.levelExplorer}: ${l10n.levelStatePending}'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.lock_outline), findsNWidgets(3));
    semantics.dispose();
  });

  testWidgets('Current level stays reached even when omitted from unlocked', (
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

    expect(find.byIcon(Icons.hiking), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsNWidgets(2));
    expect(
      find.bySemanticsLabel(
        '${l10n.levelCultural(l10n.levelAdventurer)}: ${l10n.levelStateCurrent}',
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets(
    'Max level hides target ratio even if a next target is supplied',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpProgress(
        tester,
        const ProfileProgress(
          level: ProfileLevel.ambassador,
          experience: 1200,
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

      expect(find.text(l10n.xpValue(1200)), findsOneWidget);
      expect(find.text(l10n.xpMaxLevel), findsOneWidget);
      expect(find.textContaining(' / '), findsNothing);
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, 1);
      expect(
        find.bySemanticsLabel(l10n.xpProgressSemantics(1200)),
        findsOneWidget,
      );
      semantics.dispose();
    },
  );

  testWidgets('The maximum level fills the bar and hides the next target', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    const progress = ProfileProgress(
      level: ProfileLevel.ambassador,
      experience: 1200,
      currentLevelExperience: 1000,
      unlockedLevels: {
        ProfileLevel.curious,
        ProfileLevel.explorer,
        ProfileLevel.adventurer,
        ProfileLevel.discoverer,
        ProfileLevel.ambassador,
      },
    );
    await pumpProgress(tester, progress);

    expect(find.byIcon(Icons.lock_outline), findsNothing);
    expect(
      find.bySemanticsLabel(
        '${l10n.levelCultural(l10n.levelAmbassador)}: ${l10n.levelStateCurrent}',
      ),
      findsOneWidget,
    );
    expect(
      badgeDecoration(tester, l10n.levelAmbassador).border!.top.color,
      AppTheme.forest,
    );
    expect(find.text(l10n.xpValue(1200)), findsOneWidget);
    expect(find.text(l10n.xpMaxLevel), findsOneWidget);
    expect(find.textContaining(' / '), findsNothing);
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 1);
    expect(
      find.bySemanticsLabel(l10n.xpProgressSemantics(1200)),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('0 XP shows the first badge as current and an empty bar', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    const progress = ProfileProgress(
      level: ProfileLevel.curious,
      experience: 0,
      currentLevelExperience: 0,
      nextLevelTarget: 100,
      unlockedLevels: {ProfileLevel.curious},
    );
    await pumpProgress(tester, progress);

    expect(find.text(l10n.levelCurious), findsOneWidget);
    expect(
      find.bySemanticsLabel('${l10n.levelCurious}: ${l10n.levelStateCurrent}'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.lock_outline), findsNWidgets(4));
    expect(
      badgeDecoration(tester, l10n.levelCurious).border!.top.color,
      AppTheme.forest,
    );
    expect(find.text(l10n.xpOfTarget(0, 100)), findsOneWidget);
    expect(
      find.text(l10n.xpRemainingForLevel(100, l10n.levelExplorer)),
      findsOneWidget,
    );
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 0);
    semantics.dispose();
  });

  testWidgets('Without a level, only the XP total is shown', (tester) async {
    await pumpProgress(
      tester,
      const ProfileProgress(level: null, experience: 340),
    );

    expect(find.text(l10n.xpValue(340)), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.byIcon(Icons.lock_outline), findsNothing);
    expect(find.text(l10n.levelCurious), findsNothing);
  });
}
