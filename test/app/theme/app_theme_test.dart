import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/features/activities/presentation/widgets/activity_badges.dart';
import 'package:aprop/features/activities/presentation/widgets/map_style_theme.dart';
import 'package:aprop/features/notifications/presentation/widgets/notification_badge_theme.dart';
import 'package:aprop/features/profile/presentation/widgets/profile_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG 2.1 contrast ratio between two opaque colours.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

Matcher _readable(String pair) => isA<double>().having(
  (ratio) => ratio,
  '$pair contrast (WCAG AA needs 4.5:1)',
  greaterThanOrEqualTo(4.5),
);

void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    group('$name theme meets WCAG AA for normal text', () {
      final colors = theme.colorScheme;
      final background = theme.scaffoldBackgroundColor;

      test('text and secondary text on the background and cards', () {
        for (final surface in [background, colors.surface]) {
          expect(_contrast(colors.onSurface, surface), _readable('onSurface'));
          expect(
            _contrast(colors.onSurfaceVariant, surface),
            _readable('onSurfaceVariant'),
          );
        }
        expect(
          _contrast(colors.onSurfaceVariant, colors.surfaceContainerHighest),
          _readable('onSurfaceVariant on surfaceContainerHighest'),
        );
      });

      test('accent colours used as text and their content colours', () {
        expect(_contrast(colors.primary, colors.surface), _readable('primary'));
        expect(
          _contrast(colors.onPrimary, colors.primary),
          _readable('onPrimary'),
        );
        expect(
          _contrast(colors.onSecondary, colors.secondary),
          _readable('onSecondary'),
        );
      });

      test('badges and profile palette', () {
        final badges = theme.extension<NotificationBadgeTheme>()!;
        expect(
          _contrast(badges.socialForeground, badges.socialBackground),
          _readable('social badge'),
        );
        expect(
          _contrast(badges.reminderForeground, badges.reminderBackground),
          _readable('reminder badge'),
        );
        expect(
          _contrast(colors.onSurface, badges.unreadBackground),
          _readable('unread notification'),
        );
        final palette = theme.extension<ProfilePalette>()!;
        expect(
          _contrast(palette.goldInk, palette.goldSoft),
          _readable('level badge'),
        );
        expect(
          _contrast(palette.lockedInk, palette.lockedBackground),
          _readable('locked level'),
        );
      });

      test('category and friendship badges', () {
        final badges = theme.extension<ActivityBadgeTheme>()!;
        for (final (name, foreground, background) in [
          ('music', badges.musicForeground, badges.musicBackground),
          (
            'exhibition',
            badges.exhibitionForeground,
            badges.exhibitionBackground,
          ),
          ('theatre', badges.theatreForeground, badges.theatreBackground),
          ('friend', badges.friendForeground, badges.friendBackground),
        ]) {
          expect(_contrast(foreground, background), _readable('$name badge'));
        }
      });

      test('tonal buttons read and stand out from the cards', () {
        expect(
          _contrast(colors.onSecondaryContainer, colors.secondaryContainer),
          _readable('tonal button'),
        );
        // In dark mode they looked like part of the card: they must be
        // visibly different from it.
        if (theme.brightness == Brightness.dark) {
          expect(
            _contrast(colors.secondaryContainer, colors.surface),
            greaterThanOrEqualTo(1.3),
          );
        }
      });
    });
  }

  test('in dark mode, badges are not the light pastel ones', () {
    final light = AppTheme.light.extension<ActivityBadgeTheme>()!;
    final dark = AppTheme.dark.extension<ActivityBadgeTheme>()!;
    expect(dark.musicBackground.computeLuminance(), lessThan(.1));
    expect(dark.musicBackground, isNot(light.musicBackground));
    expect(dark.friendBackground, isNot(light.friendBackground));
  });

  test('the dark theme is really dark and the light one light', () {
    expect(AppTheme.dark.brightness, Brightness.dark);
    expect(AppTheme.dark.colorScheme.brightness, Brightness.dark);
    expect(AppTheme.light.brightness, Brightness.light);
  });

  test('secondary text is readable on the cream background (DP-007)', () {
    expect(_contrast(AppTheme.muted, AppTheme.cream), _readable('muted'));
  });
  group('Theme extensions copy and blend every colour', () {
    const white = Color(0xFFFFFFFF);

    test('map style', () {
      final dark = AppTheme.dark.extension<MapStyleTheme>()!;
      List<Color> all(MapStyleTheme t) => [
        t.land,
        t.water,
        t.road,
        t.park,
        t.label,
        t.labelHalo,
        t.border,
      ];
      final other = dark.copyWith(
        land: white,
        water: white,
        road: white,
        park: white,
        label: white,
        labelHalo: white,
        border: white,
      );
      expect(all(other), everyElement(white));
      expect(all(dark.copyWith()), all(dark));
      expect(all(dark.lerp(other, 0)), all(dark));
      expect(all(dark.lerp(other, 1)), all(other));
      expect(dark.lerp(null, .5), same(dark));
    });

    test('activity badges', () {
      final dark = AppTheme.dark.extension<ActivityBadgeTheme>()!;
      List<Color> all(ActivityBadgeTheme t) => [
        t.musicBackground,
        t.musicForeground,
        t.exhibitionBackground,
        t.exhibitionForeground,
        t.theatreBackground,
        t.theatreForeground,
        t.friendBackground,
        t.friendForeground,
      ];
      final other = dark.copyWith(
        musicBackground: white,
        musicForeground: white,
        exhibitionBackground: white,
        exhibitionForeground: white,
        theatreBackground: white,
        theatreForeground: white,
        friendBackground: white,
        friendForeground: white,
      );
      expect(all(other), everyElement(white));
      expect(all(dark.copyWith()), all(dark));
      expect(all(dark.lerp(other, 0)), all(dark));
      expect(all(dark.lerp(other, 1)), all(other));
      expect(dark.lerp(null, .5), same(dark));
    });
  });

  testWidgets('Badges still work with a theme without their colours', (
    tester,
  ) async {
    final theme = ThemeData();
    expect(ActivityCategoryBadge.colorsFor('Música', theme), (
      background: theme.colorScheme.primaryContainer,
      foreground: theme.colorScheme.onPrimaryContainer,
    ));
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const Scaffold(
          body: Column(
            children: [
              ActivityCategoryBadge(category: 'Música'),
              FriendshipBadge(),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(FriendshipBadge), findsOneWidget);
  });
}
