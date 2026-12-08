import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../models/activity_category_labels.dart';

class ActivityCategoryBadge extends StatelessWidget {
  const ActivityCategoryBadge({super.key, required this.category});

  final String category;

  /// Colors de la categoria, perquè altres controls (com el selector del
  /// formulari de creació) facin servir els mateixos que la insígnia. Els
  /// dona AppTheme, amb una versió per al mode fosc.
  static ({Color background, Color foreground}) colorsFor(
    String category,
    ThemeData theme,
  ) {
    final colors = theme.colorScheme;
    final fallback = (
      background: colors.primaryContainer,
      foreground: colors.onPrimaryContainer,
    );
    // A theme without the extension (e.g. a plain ThemeData) still works.
    final badges = theme.extension<ActivityBadgeTheme>();
    if (badges == null) return fallback;
    return switch (canonicalActivityCategoryKey(category)) {
      'musica' => (
        background: badges.musicBackground,
        foreground: badges.musicForeground,
      ),
      'exposicions' => (
        background: badges.exhibitionBackground,
        foreground: badges.exhibitionForeground,
      ),
      'teatre' => (
        background: badges.theatreBackground,
        foreground: badges.theatreForeground,
      ),
      _ => fallback,
    };
  }

  @override
  Widget build(BuildContext context) {
    final categoryColors = colorsFor(category, Theme.of(context));
    final label = localizeActivityCategory(
      category,
      languageCode: context.l10n.localeName,
    );

    return _ActivityBadge(
      label: label,
      background: categoryColors.background,
      foreground: categoryColors.foreground,
    );
  }
}

/// Compact `+N` badge for extra categories beyond the visible ones.
class ActivityCategoryOverflowBadge extends StatelessWidget {
  const ActivityCategoryOverflowBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: context.l10n.actMoreCategories(count),
      excludeSemantics: true,
      child: _ActivityBadge(
        label: '+$count',
        background: colors.surfaceContainerHighest,
        foreground: colors.onSurfaceVariant,
      ),
    );
  }
}

/// La primera categoria (prioritzant-ne una que coincideixi amb el filtre
/// actiu, si n'hi ha) i, si n'hi ha més, quantes en falten («+2»).
class ActivityCategoriesSummary extends StatelessWidget {
  const ActivityCategoriesSummary({
    super.key,
    required this.categories,
    this.preferredCategories = const [],
  });

  final List<String> categories;
  final Iterable<String> preferredCategories;

  @override
  Widget build(BuildContext context) {
    final ordered = orderActivityCategoriesForFilter(
      categories,
      preferredCategories,
    );
    if (ordered.isEmpty) return const SizedBox.shrink();
    final more = ordered.length - 1;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: ActivityCategoryBadge(category: ordered.first)),
        if (more > 0) ...[
          const SizedBox(width: 4),
          ActivityCategoryOverflowBadge(count: more),
        ],
      ],
    );
  }
}

/// A star and a label distinguish external events without relying on color.
class ExternalActivityBadge extends StatelessWidget {
  const ExternalActivityBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return _ActivityBadge(
      label: context.l10n.actExternalBadge,
      background: colors.secondaryContainer,
      foreground: colors.onSecondaryContainer,
      icon: Icons.auto_awesome_outlined,
    );
  }
}

class FriendshipBadge extends StatelessWidget {
  const FriendshipBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badges = theme.extension<ActivityBadgeTheme>();
    return _ActivityBadge(
      label: context.l10n.actFriendBadge,
      background:
          badges?.friendBackground ?? theme.colorScheme.tertiaryContainer,
      foreground:
          badges?.friendForeground ?? theme.colorScheme.onTertiaryContainer,
      icon: Icons.people_outline,
    );
  }
}

class _ActivityBadge extends StatelessWidget {
  const _ActivityBadge({
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: foreground, fontWeight: FontWeight.w600),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: icon == null
            ? text
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 16, color: foreground),
                  const SizedBox(width: 6),
                  text,
                ],
              ),
      ),
    );
  }
}
//Empaqueta diseños para que sean llamdos desde activity_card.dart y se pueda mostrar el badge de amistad o el badge de categoria de actividad.

/// Colors of the category and friendship badges; supplied by AppTheme so the
/// dark mode gets its own (light pastel badges glare on a dark card).
class ActivityBadgeTheme extends ThemeExtension<ActivityBadgeTheme> {
  const ActivityBadgeTheme({
    required this.musicBackground,
    required this.musicForeground,
    required this.exhibitionBackground,
    required this.exhibitionForeground,
    required this.theatreBackground,
    required this.theatreForeground,
    required this.friendBackground,
    required this.friendForeground,
  });

  final Color musicBackground;
  final Color musicForeground;
  final Color exhibitionBackground;
  final Color exhibitionForeground;
  final Color theatreBackground;
  final Color theatreForeground;
  final Color friendBackground;
  final Color friendForeground;

  @override
  ActivityBadgeTheme copyWith({
    Color? musicBackground,
    Color? musicForeground,
    Color? exhibitionBackground,
    Color? exhibitionForeground,
    Color? theatreBackground,
    Color? theatreForeground,
    Color? friendBackground,
    Color? friendForeground,
  }) => ActivityBadgeTheme(
    musicBackground: musicBackground ?? this.musicBackground,
    musicForeground: musicForeground ?? this.musicForeground,
    exhibitionBackground: exhibitionBackground ?? this.exhibitionBackground,
    exhibitionForeground: exhibitionForeground ?? this.exhibitionForeground,
    theatreBackground: theatreBackground ?? this.theatreBackground,
    theatreForeground: theatreForeground ?? this.theatreForeground,
    friendBackground: friendBackground ?? this.friendBackground,
    friendForeground: friendForeground ?? this.friendForeground,
  );

  @override
  ActivityBadgeTheme lerp(ActivityBadgeTheme? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return ActivityBadgeTheme(
      musicBackground: mix(musicBackground, other.musicBackground),
      musicForeground: mix(musicForeground, other.musicForeground),
      exhibitionBackground: mix(
        exhibitionBackground,
        other.exhibitionBackground,
      ),
      exhibitionForeground: mix(
        exhibitionForeground,
        other.exhibitionForeground,
      ),
      theatreBackground: mix(theatreBackground, other.theatreBackground),
      theatreForeground: mix(theatreForeground, other.theatreForeground),
      friendBackground: mix(friendBackground, other.friendBackground),
      friendForeground: mix(friendForeground, other.friendForeground),
    );
  }
}
