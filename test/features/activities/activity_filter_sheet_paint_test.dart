import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/core/l10n/locale_controller.dart';
import 'package:aprop/features/activities/presentation/widgets/activity_categories_filter_sheet.dart';
import 'package:aprop/features/activities/presentation/widgets/activity_municipalities_filter_sheet.dart';
import 'package:aprop/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() => LocaleController.active = const Locale('ca'));
  tearDown(() => LocaleController.active = LocaleController.defaultLocale);

  Future<({ByteData data, int width})> capture(WidgetTester tester) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('filter-paint-capture')),
    );
    final result = await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1);
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      final width = image.width;
      image.dispose();
      return (data: data!, width: width);
    });
    return result!;
  }

  int pixel(({ByteData data, int width}) image, Offset point) => image.data
      .getUint32((point.dy.floor() * image.width + point.dx.floor()) * 4);

  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    for (final municipalities in [false, true]) {
      final kind = municipalities ? 'Municipalities' : 'Categories';
      testWidgets('$kind selection stays inside the scroll viewport in $name', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final options = List.generate(
          30,
          (index) =>
              '${municipalities ? 'Municipi' : 'Categoria'} '
              '${index.toString().padLeft(2, '0')}',
        );
        Set<String>? applied;
        await tester.pumpWidget(
          RepaintBoundary(
            key: const ValueKey('filter-paint-capture'),
            child: MaterialApp(
              theme: theme,
              locale: const Locale('ca'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: Builder(
                  builder: (context) => TextButton(
                    onPressed: () async {
                      applied = await showModalBottomSheet<Set<String>>(
                        context: context,
                        isScrollControlled: true,
                        showDragHandle: true,
                        builder: (context) => municipalities
                            ? ActivityMunicipalitiesFilterSheet(
                                initialMunicipalities: options.toSet(),
                                municipalities: [
                                  for (final option in options)
                                    (name: option, count: 1),
                                ],
                              )
                            : ActivityCategoriesFilterSheet(
                                initialCategories: options.toSet(),
                                categories: options,
                              ),
                      );
                    },
                    child: const Text('Open filters'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open filters'));
        await tester.pumpAndSettle();
        final scroll = find.byKey(const ValueKey('activity-filter-scroll'));
        final viewport = tester.getRect(scroll);
        // Both probes lie in blank padding outside the scrolling content.
        final headerProbe = Offset(viewport.left + 50, viewport.top - 4);
        final footerProbe = Offset(viewport.left + 50, viewport.bottom + 4);
        final background = pixel(await capture(tester), headerProbe);
        final state = tester.state<ScrollableState>(
          find.descendant(of: scroll, matching: find.byType(Scrollable)).first,
        );
        for (final offset in [150.0, 360.0]) {
          state.position.jumpTo(offset);
          await tester.pumpAndSettle();
          final image = await capture(tester);
          expect(
            pixel(image, headerProbe),
            background,
            reason: 'Selected row ink must not paint behind the header',
          );
          expect(
            pixel(image, footerProbe),
            background,
            reason: 'Selected row ink must not paint behind the footer',
          );
          expect(tester.getRect(scroll), viewport);
        }
        await tester.tap(find.text('Aplicar'));
        await tester.pumpAndSettle();
        expect(applied, options.toSet());
        expect(tester.takeException(), isNull);
      });
    }
  }
}
