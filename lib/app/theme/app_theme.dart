import 'package:flutter/material.dart';

import '../../features/activities/presentation/widgets/activity_badges.dart';
import '../../features/activities/presentation/widgets/map_style_theme.dart';
import '../../features/activities/presentation/widgets/user_location_marker.dart';
import '../../features/notifications/presentation/widgets/notification_badge_theme.dart';
import '../../features/profile/presentation/widgets/profile_palette.dart';

class AppTheme {
  AppTheme._();

  static const forest = Color(0xFF143C32);
  static const coral = Color(0xFFEF674F);
  static const cream = Color(0xFFF6EFE2);

  static const cardBackground = Color(0xFFFFFCF8);
  static const ink = Color(0xFF10232D);

  /// Prou fosc per a text normal (WCAG AA ≥ 4,5:1) sobre [cream] i els
  /// contenidors grisos del tema (DP-007).
  static const muted = Color(0xFF59626A);
  static const border = Color(0xFFE3DED5);
  static const selectedBackground = Color(0xFFE6EEE7);

  /// Crema verdós, una mica més fosc que el fons, per a l'acció destacada
  /// d'Inici («Crear activitat»).
  static const sage = Color(0xFFD6DCBC);

  static final light = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: cream,
    extensions: const [
      ProfilePalette(
        gold: Color(0xFFE4B63D),
        goldSoft: Color(0xFFFAEFCD),
        goldInk: Color(0xFF805E09),
        lockedBackground: Color(0xFFE9E4D5),
        lockedInk: Color(0xFF5C6359),
        // TODO(DP-089): marcs sense colors al mockup.
        frameBlue: Color(0xFF2F6FA8),
        framePurple: Color(0xFF6E4FAE),
      ),
      NotificationBadgeTheme(
        socialBackground: Color(0xFFFFF1CC),
        socialForeground: Color(0xFF785400),
        reminderBackground: Color(0xFFE1EFF8),
        reminderForeground: Color(0xFF205B83),
        unreadBackground: selectedBackground,
      ),
      // Blau com el punt de Google Maps, que la gent ja reconeix i que no es
      // confon amb els grups verds ni amb els marcadors.
      // TODO(DP-057): color sense mockup.
      UserLocationTheme(dot: Color(0xFF1A73E8)),
      ActivityBadgeTheme(
        musicBackground: Color(0xFFFFE8E2),
        musicForeground: Color(0xFFA83220),
        exhibitionBackground: Color(0xFFE3F2E5),
        exhibitionForeground: Color(0xFF225B36),
        theatreBackground: Color(0xFFECE8FF),
        theatreForeground: Color(0xFF4934A3),
        friendBackground: Color(0xFFFFF1CC),
        friendForeground: Color(0xFF785400),
      ),
    ],
    colorScheme: ColorScheme.fromSeed(
      seedColor: forest,
      primary: forest,
      onPrimary: cream,
      secondary: coral,
      onSecondary: ink,
      surface: cardBackground,
      onSurface: ink,
      onSurfaceVariant: muted,
      outlineVariant: border,
    ),
    appBarTheme: const AppBarThemeData(
      backgroundColor: cream,
      foregroundColor: forest,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: sage,
      foregroundColor: forest,
      // Més petit que el per defecte (56) perquè no tapi tant les targetes.
      // L'àrea tàctil continua sent de 48 com a mínim.
      extendedSizeConstraints: BoxConstraints.tightFor(height: 44),
      extendedPadding: EdgeInsets.symmetric(horizontal: 16),
      extendedIconLabelSpacing: 8,
      extendedTextStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: cream,
      indicatorColor: selectedBackground,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? forest
              : cardBackground;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return ink.withValues(alpha: 0.38);
          }
          return states.contains(WidgetState.selected) ? cream : ink;
        }),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: cardBackground,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: border),
      ),
    ),
  );

  // Mode fosc (#29). Verd molt fosc en lloc de negre pur, perquè l'app
  // conservi el to del logotip; el text crema i el verd menta clar tenen
  // contrast WCAG AA sobre el fons i les targetes (vegeu app_theme_test).
  static const darkBackground = Color(0xFF0F1A16);
  static const darkSurface = Color(0xFF18241F);
  static const darkInk = Color(0xFFECE6DA);
  static const darkMuted = Color(0xFFA9B3AE);
  // Prou clar perquè les vores de targetes, xips i camps es vegin.
  static const darkBorder = Color(0xFF4A5E55);
  static const darkSelectedBackground = Color(0xFF2A3D35);
  static const mint = Color(0xFF9FD8BD);
  static const darkOnMint = Color(0xFF0E2A22);
  static const lightCoral = Color(0xFFF28A75);
  static const darkSage = Color(0xFF3A5A4C);
  static const darkOnSage = Color(0xFFDCEFE3);

  static final dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: darkBackground,
    extensions: const [
      ProfilePalette(
        gold: Color(0xFFE4B63D),
        goldSoft: Color(0xFF3A3015),
        goldInk: Color(0xFFF2D27A),
        lockedBackground: Color(0xFF2A2F2B),
        lockedInk: Color(0xFFA7ADA6),
        // TODO(DP-089): marcs del mode fosc, més clars que els del clar.
        frameBlue: Color(0xFF7FB0E0),
        framePurple: Color(0xFFB69CE8),
      ),
      NotificationBadgeTheme(
        socialBackground: Color(0xFF3A3015),
        socialForeground: Color(0xFFF2D27A),
        reminderBackground: Color(0xFF16303F),
        reminderForeground: Color(0xFF9CCBEA),
        unreadBackground: Color(0xFF22342D),
      ),
      UserLocationTheme(dot: Color(0xFF4C8DF6)),
      // TODO(DP-099): colors foscos sense mockup; triats per contrast.
      ActivityBadgeTheme(
        musicBackground: Color(0xFF4A2620),
        musicForeground: Color(0xFFFFB4A3),
        exhibitionBackground: Color(0xFF1F3D2B),
        exhibitionForeground: Color(0xFFA9DDB8),
        theatreBackground: Color(0xFF302A52),
        theatreForeground: Color(0xFFCFC4FF),
        friendBackground: Color(0xFF3A3015),
        friendForeground: Color(0xFFF2D27A),
      ),
      // El mapa de Google també es posa fosc (#347): gris neutre i no gaire
      // negre, perquè els marcadors verd fosc i els carrers es distingeixin.
      // TODO(DP-099): colors sense mockup.
      MapStyleTheme(
        land: Color(0xFF3A4044),
        water: Color(0xFF223A52),
        road: Color(0xFF59626A),
        park: Color(0xFF34493D),
        label: Color(0xFFD5DADD),
        labelHalo: Color(0xFF2A2F33),
        border: Color(0xFF6B757C),
      ),
    ],
    colorScheme: ColorScheme.fromSeed(
      seedColor: forest,
      brightness: Brightness.dark,
      primary: mint,
      onPrimary: darkOnMint,
      secondary: lightCoral,
      onSecondary: Color(0xFF2A0F0A),
      surface: darkSurface,
      onSurface: darkInk,
      onSurfaceVariant: darkMuted,
      surfaceContainerLowest: darkBackground,
      surfaceContainerLow: Color(0xFF1C2924),
      surfaceContainer: Color(0xFF202E28),
      surfaceContainerHigh: Color(0xFF24332D),
      surfaceContainerHighest: Color(0xFF2B3B35),
      outline: Color(0xFF8FA69B),
      outlineVariant: darkBorder,
      // Botons tonals («Sí, hi vaig anar»): un verd que es distingeix de les
      // targetes, no el gris verdós que surt de la llavor.
      secondaryContainer: Color(0xFF2F5A49),
      onSecondaryContainer: Color(0xFFD9F2E6),
      // El logotip (verd fosc) es posa sobre aquest color en mode fosc.
      inverseSurface: cream,
      onInverseSurface: ink,
    ),
    appBarTheme: const AppBarThemeData(
      backgroundColor: darkBackground,
      foregroundColor: darkInk,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: darkSage,
      foregroundColor: darkOnSage,
      extendedSizeConstraints: BoxConstraints.tightFor(height: 44),
      extendedPadding: EdgeInsets.symmetric(horizontal: 16),
      extendedIconLabelSpacing: 8,
      extendedTextStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    ),
    // Amb una vora fina gris, els botons de contorn semblaven text: vora
    // menta i un fons molt suau perquè es vegi que es poden tocar.
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: mint, width: 1.5),
        backgroundColor: mint.withValues(alpha: .08),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: darkBackground,
      indicatorColor: darkSelectedBackground,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected) ? mint : darkSurface;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return darkInk.withValues(alpha: 0.38);
          }
          return states.contains(WidgetState.selected) ? darkOnMint : darkInk;
        }),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: darkSurface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: darkBorder),
      ),
    ),
  );
}

//Centralización de los colores y el tema de la aplicación para mantener consistencia en el diseño y facilitar cambios futuros.
//Este archivo centraliza la apariencia. Así podremos cambiar los colores de toda la app desde un único lugar.
