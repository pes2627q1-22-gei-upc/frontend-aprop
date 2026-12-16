import 'dart:convert';
import 'dart:io';

import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/core/widgets/content_image.dart';
import 'package:aprop/features/profile/presentation/widgets/profile_header.dart';
import 'package:aprop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'profile_test_data.dart';

void main() {
  setUpAll(() async {
    // Measure real glyphs rather than the fixed-width Ahem test font.
    final config = File('.dart_tool/package_config.json').absolute;
    final packages =
        (jsonDecode(await config.readAsString()) as Map)['packages'] as List;
    final flutter = packages.cast<Map<String, dynamic>>().singleWhere(
      (package) => package['name'] == 'flutter',
    );
    final sdk = Directory.fromUri(
      config.uri.resolve(flutter['rootUri'] as String),
    ).parent.parent;
    final bytes = await File(
      '${sdk.path}/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
    ).readAsBytes();
    await (FontLoader(
      'ProfileLayoutRoboto',
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  });

  Future<void> pumpHeader(
    WidgetTester tester, {
    double scale = 1,
    double width = 390,
    String language = 'ca',
  }) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final previousLocale = LocaleController.active;
    LocaleController.active = Locale(language);
    addTearDown(() => LocaleController.active = previousLocale);
    final theme = AppTheme.light;
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: theme.copyWith(
          textTheme: theme.textTheme.apply(fontFamily: 'ProfileLayoutRoboto'),
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ProfileHeader(
              profile: sampleProfile(),
              onEdit: () {},
              onShare: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final language in ['ca', 'es', 'en']) {
    for (final scale in [1.25, 1.3, 1.5]) {
      testWidgets('Profile labels remain whole at $scale in $language', (
        tester,
      ) async {
        await pumpHeader(tester, scale: scale, language: language);
        final l10n = lookupAppLocalizations(Locale(language));
        final avatarBottom = tester.getBottomLeft(find.byType(ContentImage)).dy;
        for (final label in [
          l10n.statPlans,
          l10n.statFriends,
          l10n.statRating,
        ]) {
          final finder = find.text(label);
          expect(tester.getTopLeft(finder).dy, greaterThan(avatarBottom));
          final paragraph = tester.renderObject<RenderParagraph>(finder);
          final boxes = paragraph.getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: label.length),
          );
          expect(boxes.map((box) => box.top).toSet(), hasLength(1));
          expect(paragraph.didExceedMaxLines, isFalse);
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Normal text keeps statistics beside the avatar', (tester) async {
    await pumpHeader(tester);
    expect(
      tester.getTopLeft(find.text('Valoració')).dy,
      lessThan(tester.getBottomLeft(find.byType(ContentImage)).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('A narrow screen keeps statistics below the avatar', (
    tester,
  ) async {
    await pumpHeader(tester, width: 320);
    expect(
      tester.getTopLeft(find.text('Valoració')).dy,
      greaterThan(tester.getBottomLeft(find.byType(ContentImage)).dy),
    );
    expect(tester.takeException(), isNull);
  });
}
